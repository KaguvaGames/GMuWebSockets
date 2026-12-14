// GMuWebSockets: the uws_* functions (GML thread). They validate, copy and post work to the loop thread.
#include "GMuWebSockets_native.h"
#include "uws_core.h"

#include <climits>
#include <cstring>

using namespace gm::wire;
using namespace gm_structs;
using namespace gm_enums;
using namespace uwsx;

namespace
{
Core& C() { return Core::get(); }

std::int32_t fail(UwsError e, std::string msg)
{
    C().set_error(std::move(msg));
    return (std::int32_t)e;
}

std::int32_t ok()
{
    C().set_error("");
    return (std::int32_t)UwsError::Ok;
}

bool start()
{
    if (C().ensure_started()) return true;
    C().set_error("could not start the network thread");
    return false;
}

std::shared_ptr<ConnRec> find_conn(std::int32_t id)
{
    std::lock_guard<std::mutex> lock(C().mtx);
    auto it = C().conns.find(id);
    return it == C().conns.end() ? nullptr : it->second;
}

std::shared_ptr<ServerRec> find_server(std::int32_t id)
{
    std::lock_guard<std::mutex> lock(C().mtx);
    auto it = C().servers.find(id);
    return it == C().servers.end() ? nullptr : it->second;
}

// Validates a buffer slice; on success `out` views the bytes
std::int32_t slice(GMBuffer& buf, std::int32_t offset, std::int32_t size, std::string_view& out)
{
    if (!buf.data()) return fail(UwsError::InvalidArgument, "the buffer does not exist");
    if (offset < 0 || size < 0 || (std::uint64_t)offset + (std::uint64_t)size > buf.length())
        return fail(UwsError::InvalidArgument, "offset / size are outside the buffer");
    out = std::string_view((const char*)buf.data() + offset, (std::size_t)size);
    return 0;
}

std::int32_t send_impl(std::int32_t connection, std::string payload, bool binary)
{
    auto c = find_conn(connection);
    if (!c) return fail(UwsError::InvalidHandle, "no such connection");
    if (c->state.load() != (int)State::Open) return fail(UwsError::NotConnected, "the connection is not open");
    int op = binary ? 2 : 1;
    C().post([c, payload = std::move(payload), op] {
        auto& core = Core::get();
        if (c->kind == Kind::Server)
        {
            if (!c->ws) return;
            c->ws->send(payload, (uWS::OpCode)op);
            c->buffered = (std::int64_t)c->ws->getBufferedAmount();
            core.messages_out++;
            core.bytes_out += payload.size();
        }
        else if (c->client)
            client_send(c->client, op, payload);
    });
    return ok();
}

std::int32_t broadcast_impl(std::int32_t server, std::string payload, bool binary)
{
    auto s = find_server(server);
    if (!s) return fail(UwsError::InvalidHandle, "no such server");
    if (s->http_only) return fail(UwsError::Unsupported, "an HTTP-only server has no WebSocket connections");
    auto op = binary ? uWS::OpCode::BINARY : uWS::OpCode::TEXT;
    C().post([s, payload = std::move(payload), op] {
        auto& core = Core::get();
        for (auto& [id, ws] : s->live)
        {
            ws->send(payload, op);
            if (auto& c = ws->getUserData()->conn) c->buffered = (std::int64_t)ws->getBufferedAmount();
            core.messages_out++;
            core.bytes_out += payload.size();
        }
    });
    return ok();
}

std::int32_t publish_impl(std::int32_t server, std::string_view topic, std::string payload, bool binary)
{
    auto s = find_server(server);
    if (!s) return fail(UwsError::InvalidHandle, "no such server");
    if (s->http_only) return fail(UwsError::Unsupported, "an HTTP-only server has no WebSocket connections");
    if (topic.empty()) return fail(UwsError::InvalidArgument, "empty topic");
    auto op = binary ? uWS::OpCode::BINARY : uWS::OpCode::TEXT;
    C().post([s, topic = std::string(topic), payload = std::move(payload), op] {
        if (!s->app) return;
        auto& core = Core::get();
        unsigned int n = s->app->numSubscribers(topic);
        s->app->publish(topic, payload, op);
        core.messages_out += n;
        core.bytes_out += (std::uint64_t)n * payload.size();
    });
    return ok();
}

ServerSettings read_server_settings(const std::optional<UwsServerSettings>& in, std::string& err)
{
    ServerSettings s;
    if (in)
    {
        if (in->port) s.port = *in->port;
        if (in->host) s.host = *in->host;
        if (in->path) s.path = *in->path;
        if (in->max_payload) s.max_payload = *in->max_payload;
        if (in->idle_timeout) s.idle_timeout = *in->idle_timeout;
        if (in->max_backpressure) s.max_backpressure = *in->max_backpressure;
        if (in->close_on_backpressure_limit) s.close_on_backpressure_limit = *in->close_on_backpressure_limit;
        if (in->send_pings) s.send_pings = *in->send_pings;
        if (in->max_body) s.max_body = *in->max_body;
        if (in->request_timeout) s.request_timeout = *in->request_timeout;
    }
    if (s.port < 0 || s.port > 65535) err = "port must be 0..65535";
    else if (s.path.empty() || s.path[0] != '/') err = "path must start with /";
    else if (s.max_payload < 1) err = "max_payload must be > 0";
    else if (s.idle_timeout != 0 && (s.idle_timeout < 8 || s.idle_timeout > 960)) err = "idle_timeout must be 0 or 8..960";
    else if (s.max_backpressure < 0) err = "max_backpressure must be >= 0";
    else if (s.max_body < 0) err = "max_body must be >= 0";
    else if (s.request_timeout < 1) err = "request_timeout must be > 0";
    if (s.host == "0.0.0.0" || s.host == "*") s.host.clear();   // every interface (IPv4 and IPv6)
    return s;
}

std::int32_t listen_impl(const std::shared_ptr<ServerRec>& srv)
{
    if (!start()) return (std::int32_t)UwsError::ShutDown;
    int result = 0;
    if (!C().run_sync([srv] { return server_listen_on_loop(srv); }, result))
        return fail(UwsError::Timeout, "the network thread did not answer");
    if (result < 0)
        return fail((UwsError)result, "could not listen on " + (srv->cfg.host.empty() ? std::string("*") : srv->cfg.host) + ":" +
                                          std::to_string(srv->cfg.port) + " (port in use or not allowed)");
    {
        std::lock_guard<std::mutex> lock(C().mtx);
        C().servers[srv->id] = srv;
    }
    ok();
    return srv->id;
}

std::int32_t respond_impl(std::int32_t request, std::int32_t status, std::string_view headers, std::string body)
{
    if (status < 100 || status > 999) return fail(UwsError::InvalidArgument, "status must be 100..999");
    std::shared_ptr<HttpReq> r;
    {
        std::lock_guard<std::mutex> lock(C().mtx);
        auto it = C().requests.find(request);
        if (it == C().requests.end()) return fail(UwsError::InvalidHandle, "no such request (answered, timed out or the client left)");
        r = it->second;
        C().requests.erase(it);
    }
    C().bytes_out += body.size();
    C().post([r, status, h = std::string(headers), body = std::move(body)] { http_send_response(r, status, h, body); });
    return ok();
}
}  // namespace

// ---------------------------------------------------------------------------------------------------------------------
// General
// ---------------------------------------------------------------------------------------------------------------------

std::string uws_get_version()
{
    return std::string("GMuWebSockets ") + kExtVersion + " (uWebSockets " + kUwsVersion + ", uSockets " +
           kUsocketsVersion + ")";
}

std::string uws_last_error() { return C().last_error(); }

void uws_shutdown() { C().shutdown(); }

UwsStats uws_get_stats()
{
    auto& c = C();
    UwsStats s{};
    std::lock_guard<std::mutex> lock(c.mtx);
    s.servers = (std::int32_t)c.servers.size();
    int server_conns = 0;
    for (auto& [id, srv] : c.servers) server_conns += srv->connections.load();
    s.server_connections = server_conns;
    s.client_connections = c.client_connections.load();
    s.messages_in = (double)c.messages_in.load();
    s.messages_out = (double)c.messages_out.load();
    s.bytes_in = (double)c.bytes_in.load();
    s.bytes_out = (double)c.bytes_out.load();
    s.http_requests = (double)c.http_requests.load();
    s.pending_messages = (std::int32_t)c.messages.size();
    s.pending_requests = (std::int32_t)c.requests.size();
    return s;
}

// ---------------------------------------------------------------------------------------------------------------------
// Servers
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t uws_server_listen(const std::optional<UwsServerSettings>& settings, const GMFunction& on_open,
                               const GMFunction& on_message, const GMFunction& on_close)
{
    std::string err;
    auto cfg = read_server_settings(settings, err);
    if (!err.empty()) return fail(UwsError::InvalidArgument, err);
    auto srv = std::make_shared<ServerRec>();
    srv->id = C().next_server.fetch_add(1);
    srv->cfg = cfg;
    srv->on_open = on_open;
    srv->on_message = on_message;
    srv->on_close = on_close;
    return listen_impl(srv);
}

std::int32_t uws_http_listen(const std::optional<UwsServerSettings>& settings, const GMFunction& on_request)
{
    std::string err;
    auto cfg = read_server_settings(settings, err);
    if (!err.empty()) return fail(UwsError::InvalidArgument, err);
    auto srv = std::make_shared<ServerRec>();
    srv->id = C().next_server.fetch_add(1);
    srv->http_only = true;
    srv->cfg = cfg;
    srv->on_request = on_request;
    srv->has_request = true;
    return listen_impl(srv);
}

std::int32_t uws_server_on_request(std::int32_t server, const GMFunction& on_request)
{
    auto s = find_server(server);
    if (!s) return fail(UwsError::InvalidHandle, "no such server");
    {
        std::lock_guard<std::mutex> lock(C().mtx);
        s->on_request = on_request;
        s->has_request = true;
    }
    return ok();
}

std::int32_t uws_server_close(std::int32_t server)
{
    std::shared_ptr<ServerRec> s;
    {
        std::lock_guard<std::mutex> lock(C().mtx);
        auto it = C().servers.find(server);
        if (it == C().servers.end()) return fail(UwsError::InvalidHandle, "no such server");
        s = it->second;
        C().servers.erase(it);
    }
    s->closed = true;
    C().post([s] { server_close_on_loop(s); });
    return ok();
}

std::int32_t uws_server_get_port(std::int32_t server)
{
    auto s = find_server(server);
    if (!s) return fail(UwsError::InvalidHandle, "no such server");
    ok();
    return s->port.load();
}

std::int32_t uws_server_get_connection_count(std::int32_t server)
{
    auto s = find_server(server);
    if (!s) return fail(UwsError::InvalidHandle, "no such server");
    ok();
    return s->connections.load();
}

std::int32_t uws_server_broadcast(std::int32_t server, GMBuffer data, std::int32_t offset, std::int32_t size, bool binary)
{
    std::string_view v;
    if (auto e = slice(data, offset, size, v)) return e;
    return broadcast_impl(server, std::string(v), binary);
}

std::int32_t uws_server_broadcast_text(std::int32_t server, std::string_view text)
{
    return broadcast_impl(server, std::string(text), false);
}

// ---------------------------------------------------------------------------------------------------------------------
// Pub/sub
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t uws_subscribe(std::int32_t connection, std::string_view topic)
{
    auto c = find_conn(connection);
    if (!c) return fail(UwsError::InvalidHandle, "no such connection");
    if (c->kind != Kind::Server) return fail(UwsError::Unsupported, "topics are for server connections");
    if (topic.empty()) return fail(UwsError::InvalidArgument, "empty topic");
    if (c->state.load() != (int)State::Open) return fail(UwsError::NotConnected, "the connection is not open");
    {
        std::lock_guard<std::mutex> lock(C().mtx);
        c->topics.insert(std::string(topic));
    }
    C().post([c, t = std::string(topic)] {
        if (c->ws) c->ws->subscribe(t);
    });
    return ok();
}

std::int32_t uws_unsubscribe(std::int32_t connection, std::string_view topic)
{
    auto c = find_conn(connection);
    if (!c) return fail(UwsError::InvalidHandle, "no such connection");
    if (c->kind != Kind::Server) return fail(UwsError::Unsupported, "topics are for server connections");
    {
        std::lock_guard<std::mutex> lock(C().mtx);
        c->topics.erase(std::string(topic));
    }
    C().post([c, t = std::string(topic)] {
        if (c->ws) c->ws->unsubscribe(t);
    });
    return ok();
}

bool uws_is_subscribed(std::int32_t connection, std::string_view topic)
{
    auto c = find_conn(connection);
    if (!c) return false;
    std::lock_guard<std::mutex> lock(C().mtx);
    return c->topics.count(std::string(topic)) > 0;
}

std::int32_t uws_server_publish(std::int32_t server, std::string_view topic, GMBuffer data, std::int32_t offset, std::int32_t size,
                                bool binary)
{
    std::string_view v;
    if (auto e = slice(data, offset, size, v)) return e;
    return publish_impl(server, topic, std::string(v), binary);
}

std::int32_t uws_server_publish_text(std::int32_t server, std::string_view topic, std::string_view text)
{
    return publish_impl(server, topic, std::string(text), false);
}

std::int32_t uws_server_get_subscriber_count(std::int32_t server, std::string_view topic)
{
    auto s = find_server(server);
    if (!s) return fail(UwsError::InvalidHandle, "no such server");
    std::string t(topic);
    int n = 0;
    {
        std::lock_guard<std::mutex> lock(C().mtx);
        for (auto& [id, c] : C().conns)
            if (c->server == server && c->state.load() == (int)State::Open && c->topics.count(t)) n++;
    }
    ok();
    return n;
}

// ---------------------------------------------------------------------------------------------------------------------
// Client
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t uws_client_connect(std::string_view url, const std::optional<UwsClientSettings>& settings, const GMFunction& on_open,
                                const GMFunction& on_message, const GMFunction& on_close)
{
    ClientSettings cfg;
    if (settings)
    {
        if (settings->max_payload) cfg.max_payload = *settings->max_payload;
        if (settings->connect_timeout) cfg.connect_timeout = *settings->connect_timeout;
        if (settings->protocol) cfg.protocol = *settings->protocol;
        if (settings->headers) cfg.headers = *settings->headers;
    }
    if (cfg.max_payload < 1) return fail(UwsError::InvalidArgument, "max_payload must be > 0");
    if (cfg.connect_timeout < 1 || cfg.connect_timeout > 240) return fail(UwsError::InvalidArgument, "connect_timeout must be 1..240");
    if (!start()) return (std::int32_t)UwsError::ShutDown;
    ok();
    return client_connect(url, cfg, on_open, on_message, on_close);
}

// ---------------------------------------------------------------------------------------------------------------------
// Connections
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t uws_send(std::int32_t connection, GMBuffer data, std::int32_t offset, std::int32_t size, bool binary)
{
    std::string_view v;
    if (auto e = slice(data, offset, size, v)) return e;
    return send_impl(connection, std::string(v), binary);
}

std::int32_t uws_send_text(std::int32_t connection, std::string_view text) { return send_impl(connection, std::string(text), false); }

std::int32_t uws_ping(std::int32_t connection)
{
    auto c = find_conn(connection);
    if (!c) return fail(UwsError::InvalidHandle, "no such connection");
    if (c->state.load() != (int)State::Open) return fail(UwsError::NotConnected, "the connection is not open");
    C().post([c] {
        if (c->kind == Kind::Server)
        {
            if (c->ws) c->ws->send("", uWS::OpCode::PING);
        }
        else if (c->client)
            client_send(c->client, 9, "");
    });
    return ok();
}

std::int32_t uws_close(std::int32_t connection, std::int32_t code, std::string_view reason)
{
    auto c = find_conn(connection);
    if (!c) return fail(UwsError::InvalidHandle, "no such connection");
    if (!(code == 1000 || (code >= 3000 && code <= 4999))) return fail(UwsError::InvalidArgument, "code must be 1000 or 3000..4999");
    if (reason.size() > 123) return fail(UwsError::InvalidArgument, "reason is longer than 123 bytes");
    int expected = (int)State::Open;
    c->state.compare_exchange_strong(expected, (int)State::Closing);
    C().post([c, code, r = std::string(reason)] {
        if (c->kind == Kind::Server)
        {
            if (c->ws) c->ws->end(code, r);
        }
        else if (c->client)
            client_close(c->client, code, r);
    });
    return ok();
}

std::int32_t uws_terminate(std::int32_t connection)
{
    auto c = find_conn(connection);
    if (!c) return fail(UwsError::InvalidHandle, "no such connection");
    C().post([c] {
        if (c->kind == Kind::Server)
        {
            if (c->ws) c->ws->close();
        }
        else if (c->client)
            client_terminate(c->client);
    });
    return ok();
}

UwsConnectionState uws_get_state(std::int32_t connection)
{
    auto c = find_conn(connection);
    return c ? (UwsConnectionState)c->state.load() : UwsConnectionState::Closed;
}

UwsConnectionKind uws_get_kind(std::int32_t connection)
{
    auto c = find_conn(connection);
    return c ? (UwsConnectionKind)c->kind : UwsConnectionKind::None;
}

std::int32_t uws_get_server(std::int32_t connection)
{
    auto c = find_conn(connection);
    return c ? c->server : 0;
}

std::string uws_get_address(std::int32_t connection)
{
    auto c = find_conn(connection);
    if (!c) return "";
    std::lock_guard<std::mutex> lock(C().mtx);   // a client's address is set on the loop thread when it connects
    return c->address;
}

std::int32_t uws_get_buffered_amount(std::int32_t connection)
{
    auto c = find_conn(connection);
    if (!c) return fail(UwsError::InvalidHandle, "no such connection");
    auto b = c->buffered.load();
    return b > INT32_MAX ? INT32_MAX : (std::int32_t)b;
}

std::int32_t uws_message_read(std::int32_t message, GMBuffer dest, std::int32_t offset)
{
    if (!dest.data()) return fail(UwsError::InvalidArgument, "the buffer does not exist");
    std::int32_t n = 0;
    {
        std::lock_guard<std::mutex> lock(C().mtx);
        auto it = C().messages.find(message);
        if (it == C().messages.end())
        {
            C().set_error("no such message (already read, freed or older than 10 s)");
            return (std::int32_t)UwsError::InvalidHandle;
        }
        const auto& data = it->second.data;
        if (offset < 0 || (std::uint64_t)offset + data.size() > dest.length())
        {
            C().set_error("the message (" + std::to_string(data.size()) + " bytes) does not fit in the buffer at offset " +
                          std::to_string(offset));
            return (std::int32_t)UwsError::TooLarge;
        }
        std::memcpy((char*)dest.data() + offset, data.data(), data.size());
        n = (std::int32_t)data.size();
        C().messages.erase(it);
    }
    ok();
    return n;
}

std::int32_t uws_message_free(std::int32_t message)
{
    bool erased;
    {
        std::lock_guard<std::mutex> lock(C().mtx);
        erased = C().messages.erase(message) > 0;
    }
    return erased ? ok() : fail(UwsError::InvalidHandle, "no such message");
}

// ---------------------------------------------------------------------------------------------------------------------
// HTTP
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t uws_http_respond(std::int32_t request, std::int32_t status, std::string_view headers, std::string_view body)
{
    return respond_impl(request, status, headers, std::string(body));
}

std::int32_t uws_http_respond_buffer(std::int32_t request, std::int32_t status, std::string_view headers, GMBuffer data,
                                     std::int32_t offset, std::int32_t size)
{
    std::string_view v;
    if (auto e = slice(data, offset, size, v)) return e;
    return respond_impl(request, status, headers, std::string(v));
}

std::int32_t uws_http_read_body(std::int32_t request, GMBuffer dest, std::int32_t offset)
{
    if (!dest.data()) return fail(UwsError::InvalidArgument, "the buffer does not exist");
    std::int32_t n = 0;
    {
        std::lock_guard<std::mutex> lock(C().mtx);
        auto it = C().requests.find(request);
        if (it == C().requests.end())
        {
            C().set_error("no such request");
            return (std::int32_t)UwsError::InvalidHandle;
        }
        const auto& body = it->second->body;   // fixed once the request reached GML
        if (offset < 0 || (std::uint64_t)offset + body.size() > dest.length())
        {
            C().set_error("the body (" + std::to_string(body.size()) + " bytes) does not fit in the buffer");
            return (std::int32_t)UwsError::TooLarge;
        }
        std::memcpy((char*)dest.data() + offset, body.data(), body.size());
        n = (std::int32_t)body.size();
    }
    ok();
    return n;
}

std::string uws_http_get_header(std::int32_t request, std::string_view name)
{
    std::lock_guard<std::mutex> lock(C().mtx);
    auto it = C().requests.find(request);
    if (it == C().requests.end()) return "";
    auto h = it->second->headers.find(lower(name));
    return h == it->second->headers.end() ? "" : h->second;
}
