/// Server & clients: one server, five bot clients in this game.
#macro UWS_DEMO_BOTS 5
ctx = uws_demo_ctx();
ctx.server_conn = array_create(UWS_DEMO_BOTS, 0);   // server-side connection of bot i
ctx.server_closes = {};                              // server connection -> close event
ctx.bot_open = array_create(UWS_DEMO_BOTS, false);
ctx.bot_text = array_create(UWS_DEMO_BOTS, 0);
ctx.bot_bin = array_create(UWS_DEMO_BOTS, 0);
ctx.bot_close = array_create(UWS_DEMO_BOTS, undefined);
ctx.rbuf = buffer_create(256, buffer_grow, 1);

var _s = new UwsServerSettings();
_s.host = "127.0.0.1";
server = uws_demo_call(uws_server_listen(_s,
    method(ctx, function(_e)
    {
        if (!alive) return;
        var _bot = real(string_digits(_e.query));   // bots connect with ?bot=<i>
        server_conn[_bot] = _e.connection;
        uws_demo_log(self, $"server: bot {_bot} connected as #{_e.connection}");
    }),
    method(ctx, function(_e) { }),
    method(ctx, function(_e)
    {
        if (!alive) return;
        server_closes[$ string(_e.connection)] = _e;
        uws_demo_log(self, $"server: #{_e.connection} closed, code {_e.code} '{_e.reason}'");
    })
), "uws_server_listen");
port = server > 0 ? uws_server_get_port(server) : 0;

// ---- bots: each callback knows its bot index through its own bound struct ----
bots = array_create(UWS_DEMO_BOTS, 0);
for (var _i = 0; _i < UWS_DEMO_BOTS; _i++)
{
    var _me = { ctx: ctx, i: _i };
    bots[_i] = uws_client_connect($"ws://127.0.0.1:{port}/?bot={_i}", undefined,
        method(_me, function(_e) { if (ctx.alive) ctx.bot_open[i] = true; }),
        method(_me, function(_e)
        {
            if (!ctx.alive) return;
            if (_e.binary)
            {
                buffer_resize(ctx.rbuf, max(buffer_get_size(ctx.rbuf), _e.size));
                if (uws_message_read(_e.message, ctx.rbuf, 0) == _e.size && uws_demo_pattern_ok(ctx.rbuf, _e.size, 5)) ctx.bot_bin[i]++;
            }
            else ctx.bot_text[i]++;
        }),
        method(_me, function(_e)
        {
            if (!ctx.alive) return;
            ctx.bot_close[i] = _e;
            uws_demo_log(ctx, $"bot {i}: closed, code {_e.code} '{_e.reason}'");
        })
    );
}

count_true = function(_arr, _min = 1)
{
    var _n = 0;
    for (var _i = 0; _i < array_length(_arr); _i++) if (_arr[_i] >= _min) _n++;
    return _n;
};
closed_server_side = function(_bot) { return ctx.server_closes[$ string(ctx.server_conn[_bot])]; };

runner = uws_demo_runner(ctx, [
    function()
    {
        if (count_true(ctx.bot_open) < UWS_DEMO_BOTS || count_true(ctx.server_conn) < UWS_DEMO_BOTS) return false;
        uws_demo_check(ctx, "5 bots connected", uws_server_get_connection_count(server) == UWS_DEMO_BOTS, uws_server_get_connection_count(server));
        uws_demo_check(ctx, "broadcast text", uws_server_broadcast_text(server, "tick") == UwsError.Ok);
        return true;
    },
    function()
    {
        if (count_true(ctx.bot_text) < UWS_DEMO_BOTS) return false;
        uws_demo_check(ctx, "every bot got the text broadcast", true);
        var _b = uws_demo_pattern(64, 5);
        uws_demo_check(ctx, "broadcast binary", uws_server_broadcast(server, _b, 0, 64, true) == UwsError.Ok);
        buffer_delete(_b);
        return true;
    },
    function()
    {
        if (count_true(ctx.bot_bin) < UWS_DEMO_BOTS) return false;
        uws_demo_check(ctx, "every bot got the binary broadcast intact", true);
        uws_demo_check(ctx, "server pings a bot", uws_ping(ctx.server_conn[0]) == UwsError.Ok);
        uws_demo_check(ctx, "bot address on the server", uws_get_address(ctx.server_conn[0]) == "127.0.0.1", uws_get_address(ctx.server_conn[0]));
        uws_demo_check(ctx, "kick bot 0 (close 4001)", uws_close(ctx.server_conn[0], 4001, "kicked") == UwsError.Ok);
        uws_demo_check(ctx, "terminate bot 1", uws_terminate(ctx.server_conn[1]) == UwsError.Ok);
        uws_demo_check(ctx, "bot 2 leaves (close 1000)", uws_close(bots[2], 1000, "leaving") == UwsError.Ok);
        return true;
    },
    function()
    {
        if (is_undefined(ctx.bot_close[0]) || is_undefined(ctx.bot_close[1]) || is_undefined(ctx.bot_close[2])) return false;
        if (is_undefined(closed_server_side(0)) || is_undefined(closed_server_side(1)) || is_undefined(closed_server_side(2))) return false;
        uws_demo_check(ctx, "kicked bot sees 4001 'kicked'", ctx.bot_close[0].code == 4001 && ctx.bot_close[0].reason == "kicked", ctx.bot_close[0].code);
        uws_demo_check(ctx, "server: kick reported with 4001", closed_server_side(0).code == 4001, closed_server_side(0).code);
        uws_demo_check(ctx, "terminated bot sees 1006", ctx.bot_close[1].code == UwsCloseCode.Abnormal, ctx.bot_close[1].code);
        uws_demo_check(ctx, "server: terminate reported with 1006", closed_server_side(1).code == UwsCloseCode.Abnormal, closed_server_side(1).code);
        uws_demo_check(ctx, "server: bot 2 left with 1000 'leaving'", closed_server_side(2).code == 1000 && closed_server_side(2).reason == "leaving", closed_server_side(2).code);
        uws_demo_check(ctx, "bot 2 on_close 1000", ctx.bot_close[2].code == 1000, ctx.bot_close[2].code);
        uws_demo_check(ctx, "2 connections left", uws_server_get_connection_count(server) == 2, uws_server_get_connection_count(server));
        uws_demo_check(ctx, "server close", uws_server_close(server) == UwsError.Ok);
        return true;
    },
    function()
    {
        if (is_undefined(ctx.bot_close[3]) || is_undefined(ctx.bot_close[4])) return false;
        uws_demo_check(ctx, "server close: bots see 1001 'server closing'", ctx.bot_close[3].code == UwsCloseCode.GoingAway && ctx.bot_close[4].reason == "server closing",
            $"{ctx.bot_close[3].code} '{ctx.bot_close[4].reason}'");
        uws_demo_check(ctx, "server close: on_close for each", !is_undefined(closed_server_side(3)) && !is_undefined(closed_server_side(4)));
        uws_demo_check(ctx, "closed server handle is invalid", uws_server_get_port(server) == UwsError.InvalidHandle);
        server = 0;
        global.uws_page_done = true;
        return true;
    },
], 8);
