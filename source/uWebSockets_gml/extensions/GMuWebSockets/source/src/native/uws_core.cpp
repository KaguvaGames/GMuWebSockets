// GMuWebSockets: the loop thread, servers (WebSocket + pub/sub) and the HTTP server.
#include "uws_core.h"

#include <cstdio>
#include <cstring>
#include <future>
#include <iostream>

#ifdef _WIN32
#include <winsock2.h>
#include <ws2tcpip.h>
#else
#include <arpa/inet.h>
#endif

namespace uwsx
{

Core& Core::get()
{
    static Core core;
    return core;
}

void Core::set_error(std::string msg)
{
    std::lock_guard<std::mutex> lock(err_mtx_);
    last_error_ = std::move(msg);
}

std::string Core::last_error()
{
    std::lock_guard<std::mutex> lock(err_mtx_);
    return last_error_;
}

std::int32_t Core::store_message(std::string_view data)
{
    std::int32_t id = next_message.fetch_add(1);
    std::lock_guard<std::mutex> lock(mtx);
    messages[id] = StoredMessage{std::string(data), Clock::now()};
    return id;
}

// ---------------------------------------------------------------------------------------------------------------------
// Loop thread lifetime
// ---------------------------------------------------------------------------------------------------------------------

bool Core::ensure_started()
{
    if (running_.load()) return true;

    std::promise<uWS::Loop*> ready;
    auto fut = ready.get_future();
    silent = false;
    thread_ = std::thread([this, &ready] {
        uWS::Loop* loop = uWS::Loop::get();
        // A repeating timer keeps the loop alive with no sockets, and drives the 1-second housekeeping
        timer_ = us_create_timer((us_loop_t*)loop, 0, 0);
        us_timer_set(timer_, [](us_timer_t*) { Core::get().tick(); }, 1000, 1000);
        ready.set_value(loop);
        loop_main();
    });

    uWS::Loop* loop = fut.get();
    {
        std::lock_guard<std::mutex> lock(loop_mtx_);
        loop_ = loop;
    }
    running_ = true;
    return true;
}

void Core::loop_main()
{
    uWS::Loop::get()->run();

    // The loop ran out of handles (shutdown): free what is left, still on this thread
    for (auto& [app, when] : dead_apps) delete app;
    dead_apps.clear();
    if (client_ctx)
    {
        us_socket_context_free(0, client_ctx);
        client_ctx = nullptr;
    }
    clients.clear();
    uWS::Loop::get()->free();
}

void Core::loop_teardown()
{
    // Loop thread: close everything so run() returns
    std::vector<std::shared_ptr<ServerRec>> all;
    {
        std::lock_guard<std::mutex> lock(mtx);
        for (auto& [id, s] : servers) all.push_back(s);
        servers.clear();
    }
    for (auto& s : all) server_close_on_loop(s);
    client_teardown_all();
    if (timer_)
    {
        us_timer_close(timer_);
        timer_ = nullptr;
    }
}

void Core::shutdown()
{
    if (!running_.load()) return;
    silent = true;
    {
        std::lock_guard<std::mutex> lock(loop_mtx_);
        loop_->defer([this] { loop_teardown(); });
        loop_ = nullptr;
    }
    running_ = false;

    // Wait for the loop to end (a few ms). If something keeps it alive, don't hang the game's exit
    auto done = std::async(std::launch::async, [this] { thread_.join(); });
    if (done.wait_for(std::chrono::seconds(5)) != std::future_status::ready)
    {
        std::cerr << "[GMuWebSockets] the network thread did not stop in 5 seconds" << std::endl;
        done.wait();   // joining is still required before the std::thread is reused
    }

    std::lock_guard<std::mutex> lock(mtx);
    servers.clear();
    conns.clear();
    messages.clear();
    requests.clear();
    client_connections = 0;
}

bool Core::post(std::function<void()> fn)
{
    std::lock_guard<std::mutex> lock(loop_mtx_);
    if (!loop_) return false;
    loop_->defer([fn = std::move(fn)]() mutable { fn(); });
    return true;
}

bool Core::run_sync(std::function<int()> fn, int& result, int timeout_ms)
{
    auto prom = std::make_shared<std::promise<int>>();
    auto fut = prom->get_future();
    if (!post([prom, fn = std::move(fn)] { prom->set_value(fn()); })) return false;
    if (fut.wait_for(std::chrono::milliseconds(timeout_ms)) != std::future_status::ready) return false;
    result = fut.get();
    return true;
}

void Core::tick()
{
    auto now = Clock::now();

    // HTTP requests GML did not answer in time: 503
    std::vector<std::shared_ptr<HttpReq>> expired;
    int dropped = 0;
    {
        std::lock_guard<std::mutex> lock(mtx);
        for (auto it = requests.begin(); it != requests.end();)
        {
            if (it->second->deadline <= now)
            {
                expired.push_back(it->second);
                it = requests.erase(it);
            }
            else
                ++it;
        }
        for (auto it = messages.begin(); it != messages.end();)
        {
            if (now - it->second.created > std::chrono::seconds(kMessageKeepSeconds))
            {
                it = messages.erase(it);
                dropped++;
            }
            else
                ++it;
        }
    }
    for (auto& r : expired) http_send_response(r, 503, "Content-Type: text/plain", "The game did not answer in time");
    if (dropped) std::cerr << "[GMuWebSockets] dropped " << dropped << " binary message(s) never read with uws_message_read" << std::endl;

    // Apps of closed servers: deleted a little later, once uSockets has freed their closed sockets
    for (auto it = dead_apps.begin(); it != dead_apps.end();)
    {
        if (now - it->second > std::chrono::seconds(2))
        {
            delete it->first;
            it = dead_apps.erase(it);
        }
        else
            ++it;
    }
}

// ---------------------------------------------------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------------------------------------------------

std::string address_to_text(std::string_view bin)
{
    const unsigned char* b = (const unsigned char*)bin.data();
    char buf[INET6_ADDRSTRLEN + 1] = {0};
    if (bin.size() == 16)
    {
        static const unsigned char kMapped[12] = {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0xff, 0xff};
        if (std::memcmp(b, kMapped, 12) == 0)
        {
            std::snprintf(buf, sizeof(buf), "%u.%u.%u.%u", b[12], b[13], b[14], b[15]);
            return buf;
        }
        if (inet_ntop(AF_INET6, (void*)b, buf, sizeof(buf))) return buf;
        return {};
    }
    if (bin.size() == 4)
    {
        std::snprintf(buf, sizeof(buf), "%u.%u.%u.%u", b[0], b[1], b[2], b[3]);
        return buf;
    }
    return {};
}

std::string lower(std::string_view s)
{
    std::string out(s);
    for (auto& c : out)
        if (c >= 'A' && c <= 'Z') c = (char)(c - 'A' + 'a');
    return out;
}

static std::string_view trim(std::string_view s)
{
    while (!s.empty() && (s.front() == ' ' || s.front() == '\t')) s.remove_prefix(1);
    while (!s.empty() && (s.back() == ' ' || s.back() == '\t' || s.back() == '\r')) s.remove_suffix(1);
    return s;
}

static const char* status_reason(int status)
{
    switch (status)
    {
    case 200: return "OK";
    case 201: return "Created";
    case 202: return "Accepted";
    case 204: return "No Content";
    case 301: return "Moved Permanently";
    case 302: return "Found";
    case 304: return "Not Modified";
    case 307: return "Temporary Redirect";
    case 308: return "Permanent Redirect";
    case 400: return "Bad Request";
    case 401: return "Unauthorized";
    case 403: return "Forbidden";
    case 404: return "Not Found";
    case 405: return "Method Not Allowed";
    case 409: return "Conflict";
    case 413: return "Payload Too Large";
    case 415: return "Unsupported Media Type";
    case 426: return "Upgrade Required";
    case 429: return "Too Many Requests";
    case 500: return "Internal Server Error";
    case 501: return "Not Implemented";
    case 502: return "Bad Gateway";
    case 503: return "Service Unavailable";
    default: return "Status";
    }
}

// ---------------------------------------------------------------------------------------------------------------------
// HTTP
// ---------------------------------------------------------------------------------------------------------------------

void http_send_response(const std::shared_ptr<HttpReq>& r, int status, std::string_view headers, std::string_view body)
{
    if (r->aborted || r->done || !r->res) return;
    r->done = true;
    Res* res = r->res;
    std::string status_line = std::to_string(status) + " " + status_reason(status);
    bool head = r->method == "HEAD";
    res->cork([&] {
        res->writeStatus(status_line);
        std::string_view rest = headers;
        while (!rest.empty())
        {
            auto nl = rest.find('\n');
            std::string_view line = rest.substr(0, nl);
            rest = nl == std::string_view::npos ? std::string_view{} : rest.substr(nl + 1);
            auto colon = line.find(':');
            if (colon == std::string_view::npos) continue;
            auto name = trim(line.substr(0, colon));
            auto value = trim(line.substr(colon + 1));
            if (name.empty()) continue;
            std::string lname = lower(name);
            if (lname == "content-length" || lname == "transfer-encoding") continue;   // uWS writes these
            res->writeHeader(name, value);
        }
        if (head)
            res->endWithoutBody(body.size());
        else
            res->end(body);
    });
}

static void http_on_request(const std::shared_ptr<ServerRec>& srv, Res* res, uWS::HttpRequest* req)
{
    auto& core = Core::get();
    GMFunction fn;
    bool has = false;
    {
        std::lock_guard<std::mutex> lock(core.mtx);
        has = srv->has_request;
        if (has) fn = srv->on_request;
    }
    if (!has)
    {
        res->writeStatus("426 Upgrade Required")->writeHeader("Content-Type", "text/plain")->end("This server only accepts WebSocket connections");
        return;
    }

    auto r = std::make_shared<HttpReq>();
    r->id = core.next_request.fetch_add(1);
    r->server = srv->id;
    r->res = res;
    r->method = std::string(req->getCaseSensitiveMethod());
    r->max_body = (std::size_t)srv->cfg.max_body;

    gm_structs::UwsHttpRequest ev{};
    ev.request = r->id;
    ev.server = srv->id;
    ev.method = r->method;
    ev.url = std::string(req->getUrl());
    ev.query = std::string(req->getQuery());
    for (auto [key, value] : *req)
    {
        std::string k = lower(key);
        ev.headers += k;
        ev.headers += ": ";
        ev.headers += value;
        ev.headers += "\n";
        r->headers[k] = std::string(value);
    }
    ev.address = address_to_text(res->getRemoteAddress());

    res->onAborted([r] {
        r->aborted = true;
        auto& c = Core::get();
        std::lock_guard<std::mutex> lock(c.mtx);
        c.requests.erase(r->id);
    });

    int timeout = srv->cfg.request_timeout;
    res->onData([r, fn, ev = std::move(ev), timeout](std::string_view chunk, bool last) mutable {
        if (r->done || r->aborted) return;
        if (r->body.size() + chunk.size() > r->max_body)
        {
            r->done = true;
            r->res->writeStatus("413 Payload Too Large")->end("", true);
            return;
        }
        r->body.append(chunk.data(), chunk.size());
        if (!last) return;

        auto& c = Core::get();
        r->deadline = Clock::now() + std::chrono::seconds(timeout > 0 ? timeout : kDefaultRequestTimeout);
        ev.body_size = (std::int32_t)r->body.size();
        if (std::memchr(r->body.data(), 0, r->body.size()) == nullptr) ev.body = r->body;
        {
            std::lock_guard<std::mutex> lock(c.mtx);
            c.requests[r->id] = r;
        }
        c.http_requests++;
        c.bytes_in += r->body.size();
        c.notify(fn, ev);
    });
}

// ---------------------------------------------------------------------------------------------------------------------
// WebSocket server
// ---------------------------------------------------------------------------------------------------------------------

int server_listen_on_loop(const std::shared_ptr<ServerRec>& srv)
{
    auto* app = new uWS::App();
    const auto& cfg = srv->cfg;

    if (!srv->http_only)
    {
        uWS::App::WebSocketBehavior<PerSocketData> b{};
        b.compression = uWS::DISABLED;
        b.maxPayloadLength = (unsigned int)cfg.max_payload;
        b.idleTimeout = (unsigned short)cfg.idle_timeout;
        b.maxBackpressure = (unsigned int)cfg.max_backpressure;
        b.closeOnBackpressureLimit = cfg.close_on_backpressure_limit;
        b.resetIdleTimeoutOnSend = true;
        b.sendPingsAutomatically = cfg.send_pings;

        b.upgrade = [](Res* res, uWS::HttpRequest* req, us_socket_context_t* ctx) {
            PerSocketData d;
            d.url = std::string(req->getUrl());
            d.query = std::string(req->getQuery());
            auto proto = req->getHeader("sec-websocket-protocol");
            d.protocol = std::string(trim(proto.substr(0, proto.find(','))));
            for (auto [key, value] : *req)
            {
                d.headers += lower(key);
                d.headers += ": ";
                d.headers += value;
                d.headers += "\n";
            }
            res->template upgrade<PerSocketData>(std::move(d), req->getHeader("sec-websocket-key"), proto,
                                                 req->getHeader("sec-websocket-extensions"), ctx);
        };

        b.open = [srv](WS* ws) {
            auto& core = Core::get();
            auto* d = ws->getUserData();
            auto c = std::make_shared<ConnRec>();
            c->id = core.next_conn.fetch_add(1);
            c->kind = Kind::Server;
            c->server = srv->id;
            c->address = address_to_text(ws->getRemoteAddress());
            c->state = (int)State::Open;
            c->ws = ws;
            d->conn = c;
            {
                std::lock_guard<std::mutex> lock(core.mtx);
                core.conns[c->id] = c;
            }
            srv->live[c->id] = ws;
            srv->connections++;

            gm_structs::UwsOpenEvent ev{};
            ev.connection = c->id;
            ev.server = srv->id;
            ev.address = c->address;
            ev.url = std::move(d->url);
            ev.query = std::move(d->query);
            ev.protocol = std::move(d->protocol);
            ev.headers = std::move(d->headers);
            core.notify(srv->on_open, ev);
        };

        b.message = [srv](WS* ws, std::string_view msg, uWS::OpCode op) {
            auto& core = Core::get();
            auto& c = ws->getUserData()->conn;
            if (!c) return;
            core.messages_in++;
            core.bytes_in += msg.size();
            gm_structs::UwsMessageEvent ev{};
            ev.connection = c->id;
            ev.server = srv->id;
            ev.binary = op == uWS::OpCode::BINARY;
            ev.size = (std::int32_t)msg.size();
            if (ev.binary)
                ev.message = core.store_message(msg);
            else
                ev.text = std::string(msg);
            core.notify(srv->on_message, ev);
        };

        b.drain = [](WS* ws) {
            auto& c = ws->getUserData()->conn;
            if (c) c->buffered = (std::int64_t)ws->getBufferedAmount();
        };

        b.close = [srv](WS* ws, int code, std::string_view reason) {
            auto& core = Core::get();
            auto c = ws->getUserData()->conn;
            if (!c) return;
            c->state = (int)State::Closed;
            c->ws = nullptr;
            c->buffered = 0;
            {
                std::lock_guard<std::mutex> lock(core.mtx);
                core.conns.erase(c->id);
            }
            srv->live.erase(c->id);
            srv->connections--;

            gm_structs::UwsCloseEvent ev{};
            ev.connection = c->id;
            ev.server = srv->id;
            ev.code = code;
            ev.reason = std::string(reason);
            // uWS drops an over-size message without a close frame (the client sees 1006); say why on this side
            if (code == 1006 && reason.rfind("Received too big message", 0) == 0) ev.code = 1009;
            ev.was_open = true;
            core.notify(srv->on_close, ev);
        };

        app->ws<PerSocketData>(cfg.path, std::move(b));
    }

    app->any("/*", [srv](Res* res, uWS::HttpRequest* req) { http_on_request(srv, res, req); });

    us_listen_socket_t* ls = nullptr;
    if (cfg.host.empty())
        app->listen(cfg.port, [&ls](us_listen_socket_t* t) { ls = t; });
    else
        app->listen(cfg.host, cfg.port, [&ls](us_listen_socket_t* t) { ls = t; });

    if (!ls)
    {
        delete app;
        return (int)gm_enums::UwsError::ListenFailed;
    }
    srv->app = app;
    srv->listen = ls;
    srv->port = us_socket_local_port(0, (us_socket_t*)ls);
    return srv->port.load();
}

void server_close_on_loop(const std::shared_ptr<ServerRec>& srv)
{
    if (!srv->app) return;
    // Graceful close for every WebSocket (on_close fires now with GoingAway), then drop whatever is left
    std::vector<WS*> sockets;
    for (auto& [id, ws] : srv->live) sockets.push_back(ws);
    for (auto* ws : sockets) ws->end(1001, "server closing");
    srv->app->close();
    srv->listen = nullptr;
    Core::get().dead_apps.emplace_back(srv->app, Clock::now());
    srv->app = nullptr;
    srv->live.clear();
}

}  // namespace uwsx
