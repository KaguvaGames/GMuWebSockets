/// Echo: a server and a client in this game. Everything the client sends comes back.
ctx = uws_demo_ctx();
ctx.server_open = undefined;
ctx.server_close = undefined;
ctx.client_open = undefined;
ctx.client_close = undefined;
ctx.texts = [];          // text echoes the client received
ctx.bins = [];           // binary echoes: [size, pattern ok]
ctx.sent_at = 0;
ctx.rtt = -1;
ctx.sbuf = buffer_create(1024, buffer_grow, 1);   // server side read buffer
ctx.cbuf = buffer_create(1024, buffer_grow, 1);   // client side read buffer
ctx.seed = 0;

// ---- server: echoes text and binary back to the sender ----
var _s = new UwsServerSettings();
_s.host = "127.0.0.1";   // this machine only
_s.path = "/echo";       // WebSocket upgrades only on /echo
server = uws_demo_call(uws_server_listen(_s,
    method(ctx, function(_e)
    {
        if (!alive) return;
        server_open = _e;
        uws_demo_log(self, $"server: open #{_e.connection} from {_e.address}, url {_e.url}?{_e.query}, protocol '{_e.protocol}'");
    }),
    method(ctx, function(_e)
    {
        if (!alive) return;
        if (_e.binary)
        {
            buffer_resize(sbuf, max(buffer_get_size(sbuf), _e.size));
            var _n = uws_message_read(_e.message, sbuf, 0);
            uws_send(_e.connection, sbuf, 0, _n, true);
        }
        else uws_send_text(_e.connection, _e.text);
        uws_demo_log(self, $"server: echo {_e.binary ? "binary" : "text"} ({_e.size} bytes)");
    }),
    method(ctx, function(_e)
    {
        if (!alive) return;
        server_close = _e;
        uws_demo_log(self, $"server: close #{_e.connection} code {_e.code} '{_e.reason}'");
    })
), "uws_server_listen");
port = server > 0 ? uws_server_get_port(server) : 0;
url = $"ws://127.0.0.1:{port}/echo?name=demo";

// ---- client ----
var _c = new UwsClientSettings();
_c.protocol = "demo-v1";
_c.headers = "X-Demo: hello";
client = uws_client_connect(url, _c,
    method(ctx, function(_e)
    {
        if (!alive) return;
        client_open = _e;
        uws_demo_log(self, $"client: open #{_e.connection}, protocol '{_e.protocol}'");
    }),
    method(ctx, function(_e)
    {
        if (!alive) return;
        rtt = current_time - sent_at;
        if (_e.binary)
        {
            buffer_resize(cbuf, max(buffer_get_size(cbuf), _e.size));
            var _n = uws_message_read(_e.message, cbuf, 0);
            array_push(bins, [_n, uws_demo_pattern_ok(cbuf, _e.size, seed)]);
        }
        else array_push(texts, _e.text);
        uws_demo_log(self, $"client: got {_e.binary ? "binary" : "text"} ({_e.size} bytes) after {rtt} ms");
    }),
    method(ctx, function(_e)
    {
        if (!alive) return;
        client_close = _e;
        uws_demo_log(self, $"client: close code {_e.code} '{_e.reason}' (was open: {_e.was_open})");
    })
);

send_text = function(_text)
{
    ctx.sent_at = current_time;
    return uws_demo_call(uws_send_text(client, _text), "uws_send_text");
};
send_binary = function(_size, _seed)
{
    ctx.seed = _seed;
    var _b = uws_demo_pattern(_size, _seed);
    ctx.sent_at = current_time;
    var _r = uws_demo_call(uws_send(client, _b, 0, _size, true), "uws_send");
    buffer_delete(_b);
    return _r;
};

unicode_text = "hello ünicode ✓";
runner = uws_demo_runner(ctx, [
    function()
    {
        uws_demo_check(ctx, "server listens on a free port", server > 0 && port > 0, $"server {server}, port {port}");
        return true;
    },
    function()
    {
        if (is_undefined(ctx.client_open) || is_undefined(ctx.server_open)) return false;
        var _so = ctx.server_open, _co = ctx.client_open;
        uws_demo_check(ctx, "server sees 127.0.0.1", _so.address == "127.0.0.1", _so.address);
        uws_demo_check(ctx, "server sees url and query", _so.url == "/echo" && _so.query == "name=demo", _so.url + "?" + _so.query);
        uws_demo_check(ctx, "subprotocol agreed on both sides", _so.protocol == "demo-v1" && _co.protocol == "demo-v1", _so.protocol + " / " + _co.protocol);
        uws_demo_check(ctx, "handshake header reaches the server", string_pos("x-demo: hello", _so.headers) > 0);
        uws_demo_check(ctx, "kinds and states", uws_get_kind(client) == UwsConnectionKind.Client && uws_get_kind(_so.connection) == UwsConnectionKind.Server
            && uws_get_state(client) == UwsConnectionState.Open && uws_get_server(_so.connection) == server && uws_get_server(client) == 0);
        uws_demo_check(ctx, "connection count is 1", uws_server_get_connection_count(server) == 1);
        send_text(unicode_text);
        return true;
    },
    function()
    {
        if (array_length(ctx.texts) < 1) return false;
        uws_demo_check(ctx, "text echo (UTF-8)", ctx.texts[0] == unicode_text, ctx.texts[0]);
        send_binary(1000, 3);
        return true;
    },
    function()
    {
        if (array_length(ctx.bins) < 1) return false;
        uws_demo_check(ctx, "binary echo, 1000 bytes", ctx.bins[0][0] == 1000 && ctx.bins[0][1], $"{ctx.bins[0][0]} bytes");
        send_binary(200000, 11);
        return true;
    },
    function()
    {
        if (array_length(ctx.bins) < 2) return false;
        uws_demo_check(ctx, "binary echo, 200000 bytes", ctx.bins[1][0] == 200000 && ctx.bins[1][1], $"{ctx.bins[1][0]} bytes");
        uws_demo_check(ctx, "ping", uws_ping(client) == UwsError.Ok && uws_ping(ctx.server_open.connection) == UwsError.Ok);
        uws_demo_check(ctx, "buffered amount readable", uws_get_buffered_amount(client) >= 0);
        uws_demo_check(ctx, "close with a code", uws_close(client, 4000, "bye") == UwsError.Ok);
        return true;
    },
    function()
    {
        if (is_undefined(ctx.client_close) || is_undefined(ctx.server_close)) return false;
        uws_demo_check(ctx, "server gets the client's code and reason", ctx.server_close.code == 4000 && ctx.server_close.reason == "bye", $"{ctx.server_close.code} '{ctx.server_close.reason}'");
        uws_demo_check(ctx, "client on_close: its code, was open", ctx.client_close.code == 4000 && ctx.client_close.was_open, ctx.client_close.code);
        uws_demo_check(ctx, "state Closed, handle gone", uws_get_state(client) == UwsConnectionState.Closed && uws_send_text(client, "x") == UwsError.InvalidHandle);
        var _st = uws_get_stats();
        uws_demo_check(ctx, "stats count the traffic", _st.messages_in >= 6 && _st.bytes_in >= 402000, $"in {_st.messages_in} msgs / {_st.bytes_in} bytes");
        global.uws_page_done = true;
        return true;
    },
], 8);
