/// Pub/sub: six bots ask to join a room (topic); the server subscribes them and publishes to one room at a time.
rooms = ["red", "blue", "green"];
bot_count = 6;
ctx = uws_demo_ctx();
ctx.rooms = rooms;
ctx.joined = array_create(bot_count, false);
ctx.got = array_create(bot_count, 0);       // published messages each bot received
ctx.got_bin = array_create(bot_count, 0);
ctx.conn_of = array_create(bot_count, 0);   // server-side connection of bot i
ctx.rbuf = buffer_create(64, buffer_grow, 1);

var _s = new UwsServerSettings();
_s.host = "127.0.0.1";
server = uws_demo_call(uws_server_listen(_s,
    method(ctx, function(_e) { if (alive) conn_of[real(string_digits(_e.query))] = _e.connection; }),
    method(ctx, function(_e)
    {
        if (!alive || _e.binary) return;
        // "join:<room>": subscribe the sender to that topic and confirm
        if (string_pos("join:", _e.text) == 1)
        {
            var _room = string_delete(_e.text, 1, 5);
            uws_subscribe(_e.connection, _room);
            uws_send_text(_e.connection, "joined:" + _room);
            uws_demo_log(self, $"server: #{_e.connection} joined '{_room}'");
        }
    }),
    method(ctx, function(_e) { })
), "uws_server_listen");
port = server > 0 ? uws_server_get_port(server) : 0;

bots = array_create(bot_count, 0);
for (var _i = 0; _i < bot_count; _i++)
{
    var _me = { ctx: ctx, i: _i, topic: rooms[_i mod 3] };
    bots[_i] = uws_client_connect($"ws://127.0.0.1:{port}/?bot={_i}", undefined,
        method(_me, function(_e) { if (ctx.alive) uws_send_text(_e.connection, "join:" + topic); }),
        method(_me, function(_e)
        {
            if (!ctx.alive) return;
            if (_e.binary)
            {
                buffer_resize(ctx.rbuf, max(buffer_get_size(ctx.rbuf), _e.size));
                uws_message_read(_e.message, ctx.rbuf, 0);
                ctx.got_bin[i]++;
            }
            else if (string_pos("joined:", _e.text) == 1) ctx.joined[i] = true;
            else
            {
                ctx.got[i]++;
                uws_demo_log(ctx, $"bot {i} ({topic}): '{_e.text}'");
            }
        }),
        method(_me, function(_e) { })
    );
}

// bots of a room: red = 0, 3; blue = 1, 4; green = 2, 5
got_sum = function(_arr, _room_index)
{
    var _n = 0;
    for (var _i = _room_index; _i < bot_count; _i += 3) _n += _arr[_i];
    return _n;
};
wait_until = 0;

runner = uws_demo_runner(ctx, [
    function()
    {
        for (var _i = 0; _i < bot_count; _i++) if (!ctx.joined[_i]) return false;
        uws_demo_check(ctx, "6 bots joined their rooms", true);
        uws_demo_check(ctx, "is_subscribed", uws_is_subscribed(ctx.conn_of[0], "red") && !uws_is_subscribed(ctx.conn_of[1], "red"));
        uws_demo_check(ctx, "2 subscribers per room", uws_server_get_subscriber_count(server, "red") == 2 && uws_server_get_subscriber_count(server, "blue") == 2,
            uws_server_get_subscriber_count(server, "red"));
        uws_demo_check(ctx, "publish to red", uws_server_publish_text(server, "red", "news for red") == UwsError.Ok);
        wait_until = current_time + 400;
        return true;
    },
    function()
    {
        if (current_time < wait_until) return false;
        uws_demo_check(ctx, "both red bots got it", got_sum(ctx.got, 0) == 2, got_sum(ctx.got, 0));
        uws_demo_check(ctx, "blue and green got nothing", got_sum(ctx.got, 1) == 0 && got_sum(ctx.got, 2) == 0);
        var _b = uws_demo_pattern(32, 1);
        uws_demo_check(ctx, "publish binary to blue", uws_server_publish(server, "blue", _b, 0, 32, true) == UwsError.Ok);
        buffer_delete(_b);
        // bot 3 leaves red (server side)
        uws_demo_check(ctx, "unsubscribe", uws_unsubscribe(ctx.conn_of[3], "red") == UwsError.Ok && !uws_is_subscribed(ctx.conn_of[3], "red"));
        uws_server_publish_text(server, "red", "second news for red");
        uws_demo_check(ctx, "publish to a topic nobody is in", uws_server_publish_text(server, "nobody", "hello?") == UwsError.Ok);
        wait_until = current_time + 400;
        return true;
    },
    function()
    {
        if (current_time < wait_until) return false;
        uws_demo_check(ctx, "blue bots got the binary", got_sum(ctx.got_bin, 1) == 2 && got_sum(ctx.got_bin, 0) == 0, got_sum(ctx.got_bin, 1));
        uws_demo_check(ctx, "after unsubscribe only bot 0 got the second red news", ctx.got[0] == 2 && ctx.got[3] == 1, $"bot0 {ctx.got[0]}, bot3 {ctx.got[3]}");
        uws_demo_check(ctx, "red has 1 subscriber", uws_server_get_subscriber_count(server, "red") == 1);
        global.uws_page_done = true;
        return true;
    },
], 8);
