// GMuWebSockets: the WebSocket client.
//
// uWebSockets has no finished client (ClientApp is a stub), so this is a small RFC 6455 client on uSockets, on the
// same loop thread as the servers: resolve (worker thread, so a slow DNS never blocks the loop) -> TCP connect ->
// HTTP/1.1 upgrade (Sec-WebSocket-Accept checked with uWS's own handshake code) -> masked frames out, frames in
// (fragmentation, ping/pong, close handshake, max payload).
#include "uws_core.h"

#include <WebSocketHandshake.h>

#include <cstring>
#include <random>

#ifdef _WIN32
#include <winsock2.h>
#include <ws2tcpip.h>
#else
#include <arpa/inet.h>
#include <netdb.h>
#include <sys/socket.h>
#endif

namespace uwsx
{

enum class Phase { Resolving, Connecting, Handshake, Open, Closing, Done };

struct ClientConn
{
    std::shared_ptr<ConnRec> rec;
    GMFunction on_open, on_message, on_close;
    ClientSettings cfg;
    std::string host, path, host_header;
    int port = 80;
    std::string key;
    // loop thread
    Phase phase = Phase::Resolving;
    us_socket_t* s = nullptr;
    std::string in, out;
    std::string frag;
    int frag_op = 0;
    int close_code = 0;
    std::string close_reason;
    bool close_sent = false;
};

namespace
{

std::mt19937& rng()
{
    static thread_local std::mt19937 gen{std::random_device{}()};
    return gen;
}

std::string base64(const unsigned char* data, std::size_t len)
{
    static const char* t = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    std::string out;
    for (std::size_t i = 0; i < len; i += 3)
    {
        unsigned v = (unsigned)data[i] << 16;
        if (i + 1 < len) v |= (unsigned)data[i + 1] << 8;
        if (i + 2 < len) v |= (unsigned)data[i + 2];
        out += t[(v >> 18) & 63];
        out += t[(v >> 12) & 63];
        out += i + 1 < len ? t[(v >> 6) & 63] : '=';
        out += i + 2 < len ? t[v & 63] : '=';
    }
    return out;
}

ClientConn* ext_of(us_socket_t* s) { return *(ClientConn**)us_socket_ext(0, s); }

std::shared_ptr<ClientConn> find_client(ClientConn* raw)
{
    if (!raw) return nullptr;
    auto& clients = Core::get().clients;
    auto it = clients.find(raw->rec->id);
    return it == clients.end() ? nullptr : it->second;
}

// Reports the end of a connection exactly once and forgets it. The socket must already be closed (or never opened)
void finish(const std::shared_ptr<ClientConn>& cc, int code, std::string reason)
{
    if (cc->phase == Phase::Done) return;
    auto& core = Core::get();
    bool was_open = cc->phase == Phase::Open || cc->phase == Phase::Closing;
    cc->phase = Phase::Done;
    cc->s = nullptr;
    cc->rec->state = (int)State::Closed;
    cc->rec->buffered = 0;
    if (was_open) core.client_connections--;
    {
        std::lock_guard<std::mutex> lock(core.mtx);
        core.conns.erase(cc->rec->id);
    }

    gm_structs::UwsCloseEvent ev{};
    ev.connection = cc->rec->id;
    ev.server = 0;
    ev.code = code;
    ev.reason = std::move(reason);
    ev.was_open = was_open;
    auto keep = cc;   // the map holds the last reference
    cc->rec->client.reset();   // break the ConnRec <-> ClientConn cycle
    core.clients.erase(cc->rec->id);
    core.notify(keep->on_close, ev);
}

void write_raw(ClientConn* cc, std::string_view data)
{
    if (!cc->s) return;
    if (cc->out.empty())
    {
        int n = us_socket_write(0, cc->s, data.data(), (int)data.size(), 0);
        if (n < 0) n = 0;
        if ((std::size_t)n < data.size()) cc->out.append(data.data() + n, data.size() - n);
    }
    else
        cc->out.append(data.data(), data.size());
    cc->rec->buffered = (std::int64_t)cc->out.size();
}

void send_frame(ClientConn* cc, int op, std::string_view payload)
{
    std::string f;
    f.reserve(payload.size() + 14);
    f += (char)(unsigned char)(0x80 | op);
    std::size_t n = payload.size();
    if (n < 126)
        f += (char)(unsigned char)(0x80 | n);
    else if (n <= 0xFFFF)
    {
        f += (char)(unsigned char)(0x80 | 126);
        f += (char)((n >> 8) & 0xFF);
        f += (char)(n & 0xFF);
    }
    else
    {
        f += (char)(unsigned char)(0x80 | 127);
        for (int i = 7; i >= 0; i--) f += (char)((n >> (i * 8)) & 0xFF);
    }
    std::uint32_t m = rng()();
    unsigned char mask[4] = {(unsigned char)(m >> 24), (unsigned char)(m >> 16), (unsigned char)(m >> 8), (unsigned char)m};
    f.append((const char*)mask, 4);
    std::size_t start = f.size();
    f.append(payload.data(), n);
    for (std::size_t i = 0; i < n; i++) f[start + i] = (char)(f[start + i] ^ mask[i & 3]);
    write_raw(cc, f);
}

void send_close(ClientConn* cc, int code, std::string_view reason)
{
    std::string p;
    if (code != 0 && code != 1005)
    {
        p += (char)((code >> 8) & 0xFF);
        p += (char)(code & 0xFF);
        p.append(reason.substr(0, 123));
    }
    send_frame(cc, 8, p);
    cc->close_sent = true;
}

// Closes the TCP socket; on_close (socket) then reports with close_code / close_reason
void close_socket(ClientConn* cc, int code, std::string reason)
{
    if (!cc->close_code)
    {
        cc->close_code = code;
        cc->close_reason = std::move(reason);
    }
    if (cc->s) us_socket_close(0, cc->s, 0, nullptr);
}

// ---- handshake ----

void start_handshake(ClientConn* cc)
{
    unsigned char raw[16];
    for (auto& b : raw) b = (unsigned char)(rng()() & 0xFF);
    cc->key = base64(raw, 16);

    std::string req = "GET " + cc->path + " HTTP/1.1\r\nHost: " + cc->host_header +
                      "\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Key: " + cc->key +
                      "\r\nSec-WebSocket-Version: 13\r\n";
    if (!cc->cfg.protocol.empty()) req += "Sec-WebSocket-Protocol: " + cc->cfg.protocol + "\r\n";
    std::string_view rest = cc->cfg.headers;
    while (!rest.empty())
    {
        auto nl = rest.find('\n');
        std::string_view line = rest.substr(0, nl);
        rest = nl == std::string_view::npos ? std::string_view{} : rest.substr(nl + 1);
        while (!line.empty() && (line.back() == '\r' || line.back() == ' ')) line.remove_suffix(1);
        if (line.find(':') != std::string_view::npos) req.append(line).append("\r\n");
    }
    req += "\r\n";
    write_raw(cc, req);
}

// Returns false when the connection was closed
bool parse_handshake(ClientConn* cc, std::size_t& consumed)
{
    auto end = cc->in.find("\r\n\r\n");
    if (end == std::string::npos)
    {
        if (cc->in.size() > 16384)
        {
            close_socket(cc, 1006, "handshake failed: response headers too large");
            return false;
        }
        consumed = 0;
        return true;
    }
    std::string_view head(cc->in.data(), end);
    consumed = end + 4;

    auto nl = head.find("\r\n");
    std::string_view status = head.substr(0, nl);
    int code = 0;
    auto sp = status.find(' ');
    if (sp != std::string_view::npos) code = std::atoi(std::string(status.substr(sp + 1, 3)).c_str());
    if (code != 101)
    {
        close_socket(cc, 1006, "handshake failed: HTTP " + std::to_string(code));
        return false;
    }

    std::string headers, accept, upgrade, protocol;
    std::string_view rest = nl == std::string_view::npos ? std::string_view{} : head.substr(nl + 2);
    while (!rest.empty())
    {
        auto e = rest.find("\r\n");
        std::string_view line = rest.substr(0, e);
        rest = e == std::string_view::npos ? std::string_view{} : rest.substr(e + 2);
        auto colon = line.find(':');
        if (colon == std::string_view::npos) continue;
        std::string name = lower(line.substr(0, colon));
        std::string_view value = line.substr(colon + 1);
        while (!value.empty() && value.front() == ' ') value.remove_prefix(1);
        headers += name + ": " + std::string(value) + "\n";
        if (name == "sec-websocket-accept") accept = value;
        else if (name == "upgrade") upgrade = lower(value);
        else if (name == "sec-websocket-protocol") protocol = value;
    }

    char expect[28];
    uWS::WebSocketHandshake::generate(cc->key.c_str(), expect);
    if (upgrade != "websocket" || accept != std::string_view(expect, 28))
    {
        close_socket(cc, 1006, "handshake failed: bad Sec-WebSocket-Accept / Upgrade");
        return false;
    }

    auto& core = Core::get();
    cc->phase = Phase::Open;
    cc->rec->state = (int)State::Open;
    core.client_connections++;
    us_socket_timeout(0, cc->s, 0);

    gm_structs::UwsOpenEvent ev{};
    ev.connection = cc->rec->id;
    ev.server = 0;
    ev.address = cc->rec->address;
    auto q = cc->path.find('?');
    ev.url = cc->path.substr(0, q);
    ev.query = q == std::string::npos ? "" : cc->path.substr(q + 1);
    ev.protocol = protocol;
    ev.headers = headers;
    core.notify(cc->on_open, ev);
    return true;
}

// ---- frames ----

void deliver(ClientConn* cc, int op, std::string_view payload)
{
    auto& core = Core::get();
    core.messages_in++;
    core.bytes_in += payload.size();
    gm_structs::UwsMessageEvent ev{};
    ev.connection = cc->rec->id;
    ev.server = 0;
    ev.binary = op == 2;
    ev.size = (std::int32_t)payload.size();
    if (ev.binary)
        ev.message = core.store_message(payload);
    else
        ev.text = std::string(payload);
    core.notify(cc->on_message, ev);
}

// Returns false when the connection was closed
bool parse_frames(ClientConn* cc, std::size_t& pos)
{
    std::string& in = cc->in;
    const std::size_t max = (std::size_t)cc->cfg.max_payload;
    while (in.size() - pos >= 2)
    {
        const unsigned char* p = (const unsigned char*)in.data() + pos;
        std::size_t avail = in.size() - pos;
        bool fin = (p[0] & 0x80) != 0;
        int op = p[0] & 0x0F;
        bool masked = (p[1] & 0x80) != 0;
        std::uint64_t len = p[1] & 0x7F;
        std::size_t hdr = 2;
        if (p[0] & 0x70)
        {
            send_close(cc, 1002, "reserved bits set");
            close_socket(cc, 1002, "protocol error: reserved bits");
            return false;
        }
        if (len == 126)
        {
            if (avail < 4) break;
            len = ((std::uint64_t)p[2] << 8) | p[3];
            hdr = 4;
        }
        else if (len == 127)
        {
            if (avail < 10) break;
            len = 0;
            for (int i = 0; i < 8; i++) len = (len << 8) | p[2 + i];
            hdr = 10;
        }
        if (masked) hdr += 4;
        if (op >= 8 && (!fin || len > 125))
        {
            send_close(cc, 1002, "bad control frame");
            close_socket(cc, 1002, "protocol error: bad control frame");
            return false;
        }
        if (len > max || (op == 0 && cc->frag.size() + len > max))
        {
            send_close(cc, 1009, "message too big");
            close_socket(cc, 1009, "message too big");
            return false;
        }
        if (avail < hdr + len) break;

        std::string payload((const char*)p + hdr, (std::size_t)len);
        if (masked)
        {
            const unsigned char* m = p + hdr - 4;
            for (std::size_t i = 0; i < payload.size(); i++) payload[i] = (char)(payload[i] ^ m[i & 3]);
        }
        pos += hdr + (std::size_t)len;

        switch (op)
        {
        case 0:   // continuation
            if (!cc->frag_op)
            {
                close_socket(cc, 1002, "protocol error: unexpected continuation");
                return false;
            }
            cc->frag += payload;
            if (fin)
            {
                int fop = cc->frag_op;
                cc->frag_op = 0;
                std::string whole;
                whole.swap(cc->frag);
                if (cc->phase == Phase::Open) deliver(cc, fop, whole);
            }
            break;
        case 1:
        case 2:
            if (cc->frag_op)
            {
                close_socket(cc, 1002, "protocol error: interleaved message");
                return false;
            }
            if (fin)
            {
                if (cc->phase == Phase::Open) deliver(cc, op, payload);
            }
            else
            {
                cc->frag_op = op;
                cc->frag = std::move(payload);
            }
            break;
        case 8:   // close
        {
            int code = 1005;
            std::string reason;
            if (payload.size() >= 2)
            {
                code = ((unsigned char)payload[0] << 8) | (unsigned char)payload[1];
                reason = payload.substr(2);
            }
            if (!cc->close_sent) send_close(cc, code == 1005 ? 1000 : code, "");
            if (cc->phase == Phase::Closing)
                close_socket(cc, cc->close_code ? cc->close_code : code, cc->close_reason);   // our close, answered
            else
                close_socket(cc, code, reason);
            return false;
        }
        case 9:   // ping
            send_frame(cc, 10, payload);
            break;
        case 10:   // pong
            break;
        default:
            send_close(cc, 1002, "unknown opcode");
            close_socket(cc, 1002, "protocol error: unknown opcode");
            return false;
        }
    }
    return true;
}

// ---- uSockets callbacks ----

us_socket_t* on_open(us_socket_t* s, int, char*, int)
{
    ClientConn* cc = ext_of(s);
    if (!cc || cc->phase != Phase::Connecting)
    {
        return us_socket_close(0, s, 0, nullptr);
    }
    cc->phase = Phase::Handshake;
    us_socket_timeout(0, s, (unsigned)cc->cfg.connect_timeout);   // the handshake gets the same budget again
    start_handshake(cc);
    return s;
}

us_socket_t* on_data(us_socket_t* s, char* data, int length)
{
    auto keep = find_client(ext_of(s));   // closing below can drop the map's reference
    ClientConn* cc = keep.get();
    if (!cc || cc->phase == Phase::Done) return s;
    cc->in.append(data, (std::size_t)length);
    std::size_t pos = 0;
    if (cc->phase == Phase::Handshake)
    {
        if (!parse_handshake(cc, pos)) return s;
        if (cc->phase != Phase::Open)
        {
            cc->in.erase(0, pos);
            return s;
        }
    }
    if (cc->phase == Phase::Open || cc->phase == Phase::Closing)
    {
        if (!parse_frames(cc, pos)) return s;
    }
    cc->in.erase(0, pos);
    return s;
}

us_socket_t* on_writable(us_socket_t* s)
{
    ClientConn* cc = ext_of(s);
    if (!cc || cc->out.empty()) return s;
    int n = us_socket_write(0, s, cc->out.data(), (int)cc->out.size(), 0);
    if (n > 0) cc->out.erase(0, (std::size_t)n);
    cc->rec->buffered = (std::int64_t)cc->out.size();
    return s;
}

us_socket_t* on_close(us_socket_t* s, int, void*)
{
    ClientConn* raw = ext_of(s);
    auto cc = find_client(raw);
    if (!cc) return s;
    cc->s = nullptr;
    int code = cc->close_code ? cc->close_code : 1006;
    std::string reason = cc->close_code ? cc->close_reason : std::string("connection lost");
    finish(cc, code, std::move(reason));
    return s;
}

us_socket_t* on_end(us_socket_t* s)
{
    ClientConn* cc = ext_of(s);
    if (cc && !cc->close_code)
    {
        cc->close_code = 1006;
        cc->close_reason = "the server closed the connection";
    }
    return us_socket_close(0, s, 0, nullptr);
}

us_socket_t* on_timeout(us_socket_t* s)
{
    ClientConn* raw = ext_of(s);
    auto cc = find_client(raw);
    if (!cc) return us_socket_close(0, s, 0, nullptr);
    if (!us_socket_is_established(0, s))
    {
        us_socket_close_connecting(0, s);
        cc->s = nullptr;
        finish(cc, 1006, "connect timed out");
        return s;
    }
    if (cc->phase == Phase::Handshake)
        close_socket(cc.get(), 1006, "handshake timed out");
    else
        close_socket(cc.get(), cc->close_code ? cc->close_code : 1006, cc->close_code ? cc->close_reason : "timed out");
    return s;
}

us_socket_t* on_connect_error(us_socket_t* s, int)
{
    // uSockets closes the connecting socket right after this, without on_close
    auto cc = find_client(ext_of(s));
    if (cc)
    {
        cc->s = nullptr;
        finish(cc, 1006, "connection refused");
    }
    return s;
}

us_socket_context_t* client_context()
{
    auto& core = Core::get();
    if (core.client_ctx) return core.client_ctx;
    us_socket_context_options_t opts{};
    auto* ctx = us_create_socket_context(0, (us_loop_t*)uWS::Loop::get(), 0, opts);
    us_socket_context_on_open(0, ctx, on_open);
    us_socket_context_on_data(0, ctx, on_data);
    us_socket_context_on_writable(0, ctx, on_writable);
    us_socket_context_on_close(0, ctx, on_close);
    us_socket_context_on_end(0, ctx, on_end);
    us_socket_context_on_timeout(0, ctx, on_timeout);
    us_socket_context_on_long_timeout(0, ctx, [](us_socket_t* s) { return s; });
    us_socket_context_on_connect_error(0, ctx, on_connect_error);
    core.client_ctx = ctx;
    return ctx;
}

void connect_on_loop(const std::shared_ptr<ClientConn>& cc, const std::string& ip)
{
    if (cc->phase != Phase::Resolving) return;   // terminated while resolving
    {
        std::lock_guard<std::mutex> lock(Core::get().mtx);
        cc->rec->address = ip;
    }
    us_socket_t* s = us_socket_context_connect(0, client_context(), ip.c_str(), cc->port, nullptr, 0, sizeof(ClientConn*));
    if (!s)
    {
        finish(cc, 1006, "connect failed to " + ip);
        return;
    }
    *(ClientConn**)us_socket_ext(0, s) = cc.get();
    cc->s = s;
    cc->phase = Phase::Connecting;
    us_socket_timeout(0, s, (unsigned)cc->cfg.connect_timeout);
}

bool is_numeric_ip(const std::string& host)
{
    unsigned char buf[16];
    return inet_pton(AF_INET, host.c_str(), buf) == 1 || inet_pton(AF_INET6, host.c_str(), buf) == 1;
}

// ws://host[:port][/path][?query]  ->  false + reason on error
bool parse_url(std::string_view url, ClientConn& cc, std::string& err)
{
    std::string lowered = lower(url.substr(0, 6));
    if (lowered.rfind("wss://", 0) == 0)
    {
        err = "wss:// is not supported (this build has no TLS)";
        return false;
    }
    if (lowered.rfind("ws://", 0) != 0)
    {
        err = "the URL must start with ws://";
        return false;
    }
    std::string_view rest = url.substr(5);
    auto slash = rest.find_first_of("/?");
    std::string_view authority = rest.substr(0, slash);
    std::string path = slash == std::string_view::npos ? "/" : std::string(rest.substr(slash));
    if (!path.empty() && path[0] == '?') path = "/" + path;
    if (authority.empty())
    {
        err = "the URL has no host";
        return false;
    }
    std::string host;
    int port = 80;
    if (authority[0] == '[')
    {
        auto close = authority.find(']');
        if (close == std::string_view::npos)
        {
            err = "bad IPv6 address in the URL";
            return false;
        }
        host = std::string(authority.substr(1, close - 1));
        auto after = authority.substr(close + 1);
        if (!after.empty())
        {
            if (after[0] != ':')
            {
                err = "bad port in the URL";
                return false;
            }
            port = std::atoi(std::string(after.substr(1)).c_str());
        }
    }
    else
    {
        auto colon = authority.rfind(':');
        host = std::string(authority.substr(0, colon));
        if (colon != std::string_view::npos) port = std::atoi(std::string(authority.substr(colon + 1)).c_str());
    }
    if (host.empty() || port <= 0 || port > 65535)
    {
        err = "bad host or port in the URL";
        return false;
    }
    cc.host = host;
    cc.port = port;
    cc.path = path;
    cc.host_header = std::string(authority);
    return true;
}

}  // namespace

// ---------------------------------------------------------------------------------------------------------------------
// API used by GMuWebSockets_native.cpp
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t client_connect(std::string_view url, const ClientSettings& cfg, const GMFunction& on_open,
                            const GMFunction& on_message, const GMFunction& on_close)
{
    auto& core = Core::get();
    auto rec = std::make_shared<ConnRec>();
    rec->id = core.next_conn.fetch_add(1);
    rec->kind = Kind::Client;
    rec->state = (int)State::Connecting;

    auto cc = std::make_shared<ClientConn>();
    cc->rec = rec;
    cc->cfg = cfg;
    cc->on_open = on_open;
    cc->on_message = on_message;
    cc->on_close = on_close;
    rec->client = cc;

    std::string err;
    bool ok = parse_url(url, *cc, err);
    {
        std::lock_guard<std::mutex> lock(core.mtx);
        core.conns[rec->id] = rec;
    }
    core.post([cc] { Core::get().clients[cc->rec->id] = cc; });

    if (!ok)
    {
        core.post([cc, err] { finish(cc, 1006, err); });
        return rec->id;
    }
    if (is_numeric_ip(cc->host))
    {
        std::string ip = cc->host;
        core.post([cc, ip] { connect_on_loop(cc, ip); });
        return rec->id;
    }

    // Resolve on a worker so a slow DNS never stalls the loop (and every server on it)
    std::string host = cc->host;
    std::thread([cc, host] {
        addrinfo hints{};
        hints.ai_family = AF_UNSPEC;
        hints.ai_socktype = SOCK_STREAM;
        addrinfo* res = nullptr;
        std::string ip, error;
        int rc = getaddrinfo(host.c_str(), nullptr, &hints, &res);
        if (rc != 0 || !res)
            error = "could not resolve " + host;
        else
        {
            char buf[INET6_ADDRSTRLEN] = {0};
            // prefer IPv4 (what most game servers listen on)
            addrinfo* pick = res;
            for (addrinfo* a = res; a; a = a->ai_next)
                if (a->ai_family == AF_INET)
                {
                    pick = a;
                    break;
                }
            if (pick->ai_family == AF_INET)
                inet_ntop(AF_INET, &((sockaddr_in*)pick->ai_addr)->sin_addr, buf, sizeof(buf));
            else
                inet_ntop(AF_INET6, &((sockaddr_in6*)pick->ai_addr)->sin6_addr, buf, sizeof(buf));
            ip = buf;
        }
        if (res) freeaddrinfo(res);
        Core::get().post([cc, ip, error] {
            if (ip.empty())
                finish(cc, 1006, error);
            else
                connect_on_loop(cc, ip);
        });
    }).detach();
    return rec->id;
}

void client_send(const std::shared_ptr<ClientConn>& cc, int opcode, std::string_view data)
{
    if (cc->phase != Phase::Open) return;
    auto& core = Core::get();
    core.messages_out++;
    core.bytes_out += data.size();
    send_frame(cc.get(), opcode, data);
}

void client_close(const std::shared_ptr<ClientConn>& cc, int code, std::string_view reason)
{
    switch (cc->phase)
    {
    case Phase::Resolving:
        finish(cc, 1006, "closed before it connected");
        break;
    case Phase::Connecting:
        if (cc->s) us_socket_close_connecting(0, cc->s);
        cc->s = nullptr;
        finish(cc, 1006, "closed before it connected");
        break;
    case Phase::Handshake:
        close_socket(cc.get(), 1006, "closed before it connected");
        break;
    case Phase::Open:
        cc->close_code = code;
        cc->close_reason = std::string(reason.substr(0, 123));
        send_close(cc.get(), code, reason);
        cc->phase = Phase::Closing;
        cc->rec->state = (int)State::Closing;
        us_socket_timeout(0, cc->s, 5);   // the server has 5 seconds to answer the close
        break;
    default:
        break;
    }
}

void client_terminate(const std::shared_ptr<ClientConn>& cc)
{
    switch (cc->phase)
    {
    case Phase::Resolving:
        finish(cc, 1006, "terminated");
        break;
    case Phase::Connecting:
        if (cc->s) us_socket_close_connecting(0, cc->s);
        cc->s = nullptr;
        finish(cc, 1006, "terminated");
        break;
    case Phase::Handshake:
    case Phase::Open:
    case Phase::Closing:
        cc->close_code = 1006;
        cc->close_reason = "terminated";
        if (cc->s) us_socket_close(0, cc->s, 0, nullptr);
        break;
    default:
        break;
    }
}

void client_teardown_all()
{
    auto& core = Core::get();
    std::vector<std::shared_ptr<ClientConn>> all;
    for (auto& [id, cc] : core.clients) all.push_back(cc);
    for (auto& cc : all)
    {
        if (cc->phase == Phase::Connecting && cc->s)
        {
            us_socket_close_connecting(0, cc->s);
            cc->s = nullptr;
            finish(cc, 1006, "shutdown");
        }
        else if (cc->s)
            us_socket_close(0, cc->s, 0, nullptr);   // on_close -> finish (silent)
        else
            finish(cc, 1006, "shutdown");
    }
    if (core.client_ctx) us_socket_context_close(0, core.client_ctx);
}

}  // namespace uwsx
