// GMuWebSockets: the network core shared by the server, HTTP and client code.
//
// Threads:
//  - The GML thread calls the uws_* functions (GMuWebSockets_native.cpp). They validate, copy what they need and post
//    work to the loop thread with Core::post (uWS::Loop::defer, the one thread-safe entry into the loop).
//  - The loop thread runs every uWS::App (servers) and the client socket context. Only it touches sockets.
//  - Events go back to GML through GMFunction::call (queued by ExtensionCore, delivered next frame on the GML thread).
// Shared tables (servers, connections, messages, requests) are guarded by Core::mtx. Fields marked "loop thread" are
// only read and written there.
#pragma once

#include "native/GMuWebSocketsInternal_native.h"

#include <App.h>
#include <libusockets.h>

#include <atomic>
#include <chrono>
#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <mutex>
#include <set>
#include <string>
#include <string_view>
#include <thread>
#include <unordered_map>
#include <vector>

namespace uwsx
{
using gm::wire::GMFunction;
using Clock = std::chrono::steady_clock;

constexpr const char* kExtVersion = "1.0.0";
constexpr const char* kUwsVersion = "20.81.0";
constexpr const char* kUsocketsVersion = "0.8.8";

constexpr int kDefaultMaxPayload = 1024 * 1024;
constexpr int kDefaultIdleTimeout = 120;
constexpr int kDefaultMaxBackpressure = 4 * 1024 * 1024;
constexpr int kDefaultMaxBody = 1024 * 1024;
constexpr int kDefaultRequestTimeout = 30;
constexpr int kDefaultConnectTimeout = 10;
constexpr int kMessageKeepSeconds = 10;

enum class Kind : int { None = 0, Server = 1, Client = 2 };
enum class State : int { Closed = 0, Connecting = 1, Open = 2, Closing = 3 };

struct ClientConn;
struct ConnRec;

// Per-socket data of a server WebSocket (uWS user data): filled by the upgrade handler, used by open
struct PerSocketData
{
    std::shared_ptr<ConnRec> conn;
    std::string url, query, protocol, headers;
};
using WS = uWS::WebSocket<false, true, PerSocketData>;
using Res = uWS::HttpResponse<false>;

struct ConnRec
{
    std::int32_t id = 0;
    Kind kind = Kind::None;
    std::int32_t server = 0;
    std::atomic<int> state{(int)State::Connecting};
    std::string address;               // set before the record is shared
    std::set<std::string> topics;      // Core::mtx (mirror of the uWS subscriptions, for uws_is_subscribed)
    std::atomic<std::int64_t> buffered{0};
    // loop thread
    WS* ws = nullptr;
    std::shared_ptr<ClientConn> client;
};

struct ServerSettings
{
    int port = 0;
    std::string host;
    std::string path = "/*";
    int max_payload = kDefaultMaxPayload;
    int idle_timeout = kDefaultIdleTimeout;
    int max_backpressure = kDefaultMaxBackpressure;
    bool close_on_backpressure_limit = true;
    bool send_pings = true;
    int max_body = kDefaultMaxBody;
    int request_timeout = kDefaultRequestTimeout;
};

struct ServerRec
{
    std::int32_t id = 0;
    bool http_only = false;
    ServerSettings cfg;
    GMFunction on_open, on_message, on_close;   // fixed at creation
    GMFunction on_request;                      // Core::mtx
    bool has_request = false;                   // Core::mtx
    std::atomic<int> port{0};
    std::atomic<int> connections{0};
    std::atomic<bool> closed{false};
    // loop thread
    uWS::App* app = nullptr;
    us_listen_socket_t* listen = nullptr;
    std::unordered_map<std::int32_t, WS*> live;
};

struct HttpReq
{
    std::int32_t id = 0;
    std::int32_t server = 0;
    std::string method;
    std::string body;
    std::map<std::string, std::string> headers;   // lower-case names; fixed once shared
    std::size_t max_body = kDefaultMaxBody;
    // loop thread
    Res* res = nullptr;
    bool aborted = false;
    bool done = false;
    Clock::time_point deadline;
};

struct ClientSettings
{
    int max_payload = kDefaultMaxPayload;
    int connect_timeout = kDefaultConnectTimeout;
    std::string protocol;
    std::string headers;
};

struct StoredMessage
{
    std::string data;
    Clock::time_point created;
};

class Core
{
public:
    static Core& get();

    // ---- GML thread ----
    bool ensure_started();
    void shutdown();
    bool running() const { return running_.load(); }
    // Posts work to the loop thread. false when the loop is not running (the work is dropped)
    bool post(std::function<void()> fn);
    // Runs fn on the loop thread and waits up to timeout_ms for its result. false on timeout / not running
    bool run_sync(std::function<int()> fn, int& result, int timeout_ms = 5000);

    void set_error(std::string msg);
    std::string last_error();

    // ---- shared tables (Core::mtx) ----
    std::mutex mtx;
    std::unordered_map<std::int32_t, std::shared_ptr<ServerRec>> servers;
    std::unordered_map<std::int32_t, std::shared_ptr<ConnRec>> conns;
    std::unordered_map<std::int32_t, StoredMessage> messages;
    std::unordered_map<std::int32_t, std::shared_ptr<HttpReq>> requests;

    std::atomic<std::int32_t> next_server{1}, next_conn{1}, next_message{1}, next_request{1};
    std::atomic<std::uint64_t> messages_in{0}, messages_out{0}, bytes_in{0}, bytes_out{0}, http_requests{0};
    std::atomic<int> client_connections{0};

    // true while shutting down: no more callbacks reach GML
    std::atomic<bool> silent{false};

    // ---- loop thread ----
    void tick();   // once a second: request timeouts, unread messages, closed apps
    std::vector<std::pair<uWS::App*, Clock::time_point>> dead_apps;
    us_socket_context_t* client_ctx = nullptr;
    std::unordered_map<std::int32_t, std::shared_ptr<ClientConn>> clients;

    // Calls a GML callback unless shutting down (thread-safe)
    template <class T>
    void notify(const GMFunction& fn, const T& event)
    {
        if (!silent.load()) fn.call(event);
    }

    std::int32_t store_message(std::string_view data);

private:
    void loop_main();
    void loop_teardown();

    std::mutex loop_mtx_;   // guards loop_ against post() from other threads during start / shutdown
    uWS::Loop* loop_ = nullptr;
    std::thread thread_;
    std::atomic<bool> running_{false};
    us_timer_t* timer_ = nullptr;

    std::mutex err_mtx_;
    std::string last_error_;
};

// ---- server.cpp (loop thread) ----
int server_listen_on_loop(const std::shared_ptr<ServerRec>& srv);
void server_close_on_loop(const std::shared_ptr<ServerRec>& srv);
void http_send_response(const std::shared_ptr<HttpReq>& r, int status, std::string_view headers, std::string_view body);

// ---- client.cpp (loop thread unless noted) ----
// GML thread: creates the connection record and starts resolving / connecting
std::int32_t client_connect(std::string_view url, const ClientSettings& cfg, const GMFunction& on_open,
                            const GMFunction& on_message, const GMFunction& on_close);
void client_send(const std::shared_ptr<ClientConn>& cc, int opcode, std::string_view data);
void client_close(const std::shared_ptr<ClientConn>& cc, int code, std::string_view reason);
void client_terminate(const std::shared_ptr<ClientConn>& cc);
void client_teardown_all();   // shutdown: close every client socket without callbacks

// ---- helpers ----
std::string address_to_text(std::string_view binary);
std::string lower(std::string_view s);
}  // namespace uwsx
