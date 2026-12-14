/// Errors: what each kind of failure looks like (return codes, uws_last_error, on_close codes and reasons).
ctx = uws_demo_ctx();
ctx.closes = {};          // name -> close event
ctx.opens = {};           // name -> true
ctx.read_small = 0;       // uws_message_read into a too small buffer
ctx.read_big = 0;         // then into a big enough one
ctx.server_too_big = undefined;   // server side close of the too-big message
ctx.small = buffer_create(10, buffer_fixed, 1);
ctx.big = buffer_create(1000, buffer_fixed, 1);
servers = [];
clients = [];

/// A client whose open / close land in ctx.opens[name] / ctx.closes[name]
connect = function(_name, _url, _settings = undefined)
{
    var _me = { ctx: ctx, name: _name };
    var _c = uws_client_connect(_url, _settings,
        method(_me, function(_e) { if (ctx.alive) ctx.opens[$ name] = true; }),
        method(_me, function(_e) { }),
        method(_me, function(_e)
        {
            if (!ctx.alive) return;
            ctx.closes[$ name] = _e;
            uws_demo_log(ctx, $"{name}: on_close {_e.code} '{_e.reason}' was_open={_e.was_open}");
        }));
    array_push(clients, _c);
    return _c;
};
listen = function(_settings, _on_open = undefined, _on_message = undefined, _on_close = undefined)
{
    var _nothing = method(ctx, function(_e) { });
    var _s = uws_server_listen(_settings, _on_open ?? _nothing, _on_message ?? _nothing, _on_close ?? _nothing);
    if (_s > 0) array_push(servers, _s);
    return _s;
};
local = function(_max_payload = undefined)
{
    var _s = new UwsServerSettings();
    _s.host = "127.0.0.1";
    _s.max_payload = _max_payload;
    return _s;
};
closed = function(_names)
{
    for (var _i = 0; _i < array_length(_names); _i++) if (!struct_exists(ctx.closes, _names[_i])) return false;
    return true;
};

runner = uws_demo_runner(ctx, [
    function()
    {
        // ---- synchronous errors: return codes + uws_last_error ----
        var _a = listen(local());
        var _taken = local();
        _taken.port = uws_server_get_port(_a);
        var _b = listen(_taken);
        uws_demo_check(ctx, "port in use: ListenFailed", _b == UwsError.ListenFailed && uws_last_error() != "", uws_last_error());
        var _bad = local();
        _bad.idle_timeout = 3;
        uws_demo_check(ctx, "idle_timeout 3: InvalidArgument", listen(_bad) == UwsError.InvalidArgument, uws_last_error());
        _bad = local();
        _bad.path = "ws";
        uws_demo_check(ctx, "path without /: InvalidArgument", listen(_bad) == UwsError.InvalidArgument, uws_last_error());
        uws_demo_check(ctx, "unknown connection: InvalidHandle", uws_send_text(987654, "x") == UwsError.InvalidHandle && uws_get_state(987654) == UwsConnectionState.Closed
            && uws_get_kind(987654) == UwsConnectionKind.None);
        uws_demo_check(ctx, "unknown server: InvalidHandle", uws_server_close(987654) == UwsError.InvalidHandle && uws_server_broadcast_text(987654, "x") == UwsError.InvalidHandle);
        uws_demo_check(ctx, "unknown message / request: InvalidHandle", uws_message_read(987654, ctx.big, 0) == UwsError.InvalidHandle
            && uws_http_respond(987654, 200, "", "") == UwsError.InvalidHandle);
        uws_demo_check(ctx, "buffer slice outside the buffer: InvalidArgument", uws_server_broadcast(_a, ctx.small, 4, 20, true) == UwsError.InvalidArgument);
        uws_demo_check(ctx, "uws_last_error cleared by a good call", uws_server_get_port(_a) > 0 && uws_last_error() == "");

        // ---- asynchronous errors: every client gets exactly one on_close ----
        var _gone = listen(local());
        var _gone_port = uws_server_get_port(_gone);
        uws_server_close(_gone);
        array_pop(servers);
        connect("refused", $"ws://127.0.0.1:{_gone_port}/");
        connect("http_url", "http://127.0.0.1/");
        connect("wss", "wss://example.com/");
        connect("no_host", "ws:///path");
        connect("dns", "ws://no-such-host.invalid:1234/");
        var _early = connect("early", $"ws://127.0.0.1:{uws_server_get_port(_a)}/");
        uws_demo_check(ctx, "send while connecting: NotConnected", uws_send_text(_early, "too soon") == UwsError.NotConnected);
        uws_demo_check(ctx, "close code 1001 from the game: InvalidArgument", uws_close(_early, 1001, "") == UwsError.InvalidArgument);

        // too big for the server: max_payload 1024, the client sends 2000 bytes
        var _small_srv = listen(local(1024), undefined, undefined, method(ctx, function(_e) { if (alive) server_too_big = _e; }));
        connect("too_big_for_server", $"ws://127.0.0.1:{uws_server_get_port(_small_srv)}/");
        // too big for the client: max_payload 1000, the server sends 4000 bytes on open
        var _cs = new UwsClientSettings();
        _cs.max_payload = 1000;
        var _sender = listen(local(), method(ctx, function(_e)
        {
            if (!alive) return;
            var _b = buffer_create(4000, buffer_fixed, 1);
            uws_send(_e.connection, _b, 0, 4000, true);
            buffer_delete(_b);
        }));
        connect("too_big_for_client", $"ws://127.0.0.1:{uws_server_get_port(_sender)}/", _cs);
        // reading a message into a buffer that is too small
        var _reader = listen(local(), undefined, method(ctx, function(_e)
        {
            if (!alive) return;
            read_small = uws_message_read(_e.message, small, 0);
            read_big = uws_message_read(_e.message, big, 0);
        }));
        connect("reader", $"ws://127.0.0.1:{uws_server_get_port(_reader)}/");
        return true;
    },
    function()
    {
        if (!struct_exists(ctx.opens, "too_big_for_server") || !struct_exists(ctx.opens, "reader")) return false;
        var _b = buffer_create(2000, buffer_fixed, 1);
        uws_send(clients[array_length(clients) - 3], _b, 0, 2000, true);   // too_big_for_server
        buffer_delete(_b);
        _b = uws_demo_pattern(100, 9);
        uws_send(clients[array_length(clients) - 1], _b, 0, 100, true);    // reader
        buffer_delete(_b);
        return true;
    },
    function()
    {
        if (!closed(["refused", "http_url", "wss", "no_host", "too_big_for_server", "too_big_for_client"]) || ctx.read_big == 0 || is_undefined(ctx.server_too_big)) return false;
        var _c = ctx.closes;
        uws_demo_check(ctx, "refused: 1006, never open", _c.refused.code == UwsCloseCode.Abnormal && !_c.refused.was_open, _c.refused.reason);
        uws_demo_check(ctx, "http:// URL rejected", _c.http_url.code == UwsCloseCode.Abnormal && string_pos("ws://", _c.http_url.reason) > 0, _c.http_url.reason);
        uws_demo_check(ctx, "wss:// rejected (no TLS)", string_pos("wss", _c.wss.reason) > 0, _c.wss.reason);
        uws_demo_check(ctx, "URL without host rejected", string_pos("host", _c.no_host.reason) > 0, _c.no_host.reason);
        var _sb = ctx.server_too_big;
        uws_demo_check(ctx, "too big for the server: server on_close 1009", is_struct(_sb) && _sb.code == UwsCloseCode.MessageTooBig, is_struct(_sb) ? $"{_sb.code} '{_sb.reason}'" : "no close");
        uws_demo_check(ctx, "too big for the server: the client sees the drop (1006)", _c.too_big_for_server.code == UwsCloseCode.Abnormal && _c.too_big_for_server.was_open, _c.too_big_for_server.reason);
        uws_demo_check(ctx, "too big for the client: 1009", _c.too_big_for_client.code == UwsCloseCode.MessageTooBig, $"{_c.too_big_for_client.code} '{_c.too_big_for_client.reason}'");
        uws_demo_check(ctx, "message_read into a small buffer: TooLarge, kept", ctx.read_small == UwsError.TooLarge && ctx.read_big == 100 && uws_demo_pattern_ok(ctx.big, 100, 9),
            $"{ctx.read_small} then {ctx.read_big}");
        return true;
    },
    function()
    {
        // DNS can take a few seconds to fail
        if (!closed(["dns"])) return false;
        uws_demo_check(ctx, "unknown host: 1006 'could not resolve'", ctx.closes.dns.code == UwsCloseCode.Abnormal && string_pos("resolve", ctx.closes.dns.reason) > 0, ctx.closes.dns.reason);
        uws_demo_check(ctx, "every failed client got its on_close", struct_names_count(ctx.closes) >= 7);
        global.uws_page_done = true;
        return true;
    },
], 12);
