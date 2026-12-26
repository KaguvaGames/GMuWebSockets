/// Speed test: GMuWebSockets' server against GameMaker's built-in WebSocket server (network_create_server_raw with
/// network_socket_ws) doing the same jobs, with the same pretend clients (GMuWebSockets clients in this game, 127.0.0.1).
/// Both servers hand their events to GML once per frame, so the game runs as fast as it can (no vsync) during the test.
/// Results: on screen, in the debug output and in <save folder>/gmuws_bench.txt. UWS_BENCH=1 (or -uws_bench) runs it
/// by itself and quits. Clients are only added, never closed, until the end (see the README: closing many clients
/// on Windows can stop the network thread).
game_set_speed(1000, gamespeed_fps);
display_reset(0, false);

ctx = {
    alive: true,
    smode: "count",   // server: "echo" sends each message back, "count" adds up the bytes
    cmode: "count",   // clients: "rtt" answers the echo with the next message, "count" counts messages
    srv_bytes: 0,     // bytes the server under test received
    open_n: { uws: 0, gm: 0 },   // clients whose handshake finished, by server
    got: 0,           // messages the clients received
    closes: 0,        // clients that closed (failed to connect, or dropped)
    t0: 0,
    rtt_left: 0,
    samples: [],
    sbuf: buffer_create(1024, buffer_grow, 1),
    pbuf: buffer_create(64, buffer_fixed, 1),
};
for (var _i = 0; _i < 64; _i++) buffer_poke(ctx.pbuf, _i, buffer_u8, _i);

// ---- GMuWebSockets server ----
var _s = new UwsServerSettings();
_s.host = "127.0.0.1";
uws_srv = uws_server_listen(_s,
    function(_e) { },
    method(ctx, function(_e)
    {
        if (!alive) return;
        if (smode == "echo")
        {
            var _n = uws_message_read(_e.message, sbuf, 0);
            uws_send(_e.connection, sbuf, 0, _n, true);
        }
        else
        {
            srv_bytes += _e.size;
            uws_message_free(_e.message);
        }
    }),
    function(_e) { });
uws_port = uws_srv > 0 ? uws_server_get_port(uws_srv) : 0;

// ---- GameMaker's own WebSocket server (raw: no GameMaker packet header, plain WebSocket frames) ----
gm_srv = -1;
gm_port = 0;
for (var _p = 47300; _p < 47340 && gm_srv < 0; _p++)
{
    gm_srv = network_create_server_raw(network_socket_ws, _p, 1000);   // 1,024 or more closed the game (runtime 2024.14.4)
    if (gm_srv >= 0) gm_port = _p;
}
gm_socks = [];   // its connected clients (the Async - Networking event keeps this list)

// ---- pretend clients ----
bots = { uws: [], gm: [] };
bot_open = {
    uws: method(ctx, function(_e) { if (alive) open_n.uws++; }),
    gm: method(ctx, function(_e) { if (alive) open_n.gm++; }),
};
bot_message = method(ctx, function(_e)
{
    if (!alive) return;
    if (_e.binary) uws_message_free(_e.message);
    if (cmode == "rtt")
    {
        array_push(samples, get_timer() - t0);
        if (--rtt_left > 0)
        {
            t0 = get_timer();
            uws_send(_e.connection, pbuf, 0, 32, true);
        }
    }
    else got++;
});
bot_close = method(ctx, function(_e) { if (alive) closes++; });

// ---- the jobs, in order; each server gets exactly the same list ----
FLOOD_COUNT = 20000;     // messages of 64 bytes from one client
CONNECT_PER_FRAME = 25;  // clients started per frame when setting up (the burst is its own case)
LIMITS = { connect: 30000, rtt: 30000, burst: 5000, bcast: 30000, flood: 15000 };
results = {};            // case -> { uws, gm } as text
order = [];              // cases in the order they were measured
lines = [];              // what the screen shows
jobs = [];
// Groups: "a" round trip, "b" 100 clients, "c" 1,000 clients, "d" messages per second, "e" a burst of connections.
// UWS_BENCH=<group>-<uws|gm> runs one group against one server (a fresh game for each, see the README); any other
// value, or the menu, runs everything.
group = instance_exists(obj_uws_demo_app) ? obj_uws_demo_app.bench_group : "";
var _keys = ["uws", "gm"];
for (var _k = 0; _k < 2; _k++)
{
    var _key = _keys[_k];
    var _all = [
        { grp: "a", kind: "connect", key: _key, n: 1 },
        { grp: "a", kind: "rtt", key: _key, warm: 50, count: 300 },
        { grp: "d", kind: "connect", key: _key, n: 1 },
        { grp: "d", kind: "flood", key: _key, rounds: 6 },
        { grp: "e", kind: "burst", key: _key, n: 100 },       // 100 clients connect in the same frame: how many get in
        { grp: "b", kind: "connect", key: _key, n: 100 },
        { grp: "b", kind: "bcast", key: _key, n: 100, rounds: 22 },
        { grp: "c", kind: "connect", key: _key, n: 1000, timed: true },
        { grp: "c", kind: "bcast", key: _key, n: 1000, rounds: 22 },
    ];
    for (var _i = 0; _i < array_length(_all); _i++)
        if (group == "" || group == _all[_i].grp + "-" + _key) array_push(jobs, _all[_i]);
}
job_i = 0;
finished = false;
auto_quit = instance_exists(obj_uws_demo_app) && obj_uws_demo_app.bench;   // UWS_BENCH=1: quit when done

bench_median = function(_a)
{
    var _n = array_length(_a);
    if (_n == 0) return -1;
    var _c = array_create(_n);
    array_copy(_c, 0, _a, 0, _n);
    array_sort(_c, true);
    return (_n mod 2) ? _c[_n div 2] : (_c[_n div 2 - 1] + _c[_n div 2]) / 2;
};
record = function(_case, _key, _text)
{
    if (!struct_exists(results, _case)) { results[$ _case] = { uws: "-", gm: "-" }; array_push(order, _case); }
    results[$ _case][$ _key] = _text;
    var _line = $"{_key == "uws" ? "GMuWebSockets" : "GameMaker"}: {_case}: {_text}";
    array_push(lines, _line);
    show_debug_message("[GMuWebSockets bench] " + _line);
};
server_count = function(_key) { return _key == "uws" ? uws_server_get_connection_count(uws_srv) : array_length(gm_socks); };
url_of = function(_key) { return _key == "uws" ? $"ws://127.0.0.1:{uws_port}/" : $"ws://127.0.0.1:{gm_port}/"; };
add_clients = function(_key, _count)
{
    repeat (_count) array_push(bots[$ _key], uws_client_connect(url_of(_key), undefined, bot_open[$ _key], bot_message, bot_close));
};
send_all = function(_key)
{
    if (_key == "uws") uws_server_broadcast(uws_srv, ctx.pbuf, 0, 64, true);
    else for (var _i = 0; _i < array_length(gm_socks); _i++) network_send_raw(gm_socks[_i], ctx.pbuf, 64);
};
ms = function(_us) { return _us < 10000 ? string_format(_us / 1000, 1, 2) + " ms" : string_format(_us / 1000, 1, 0) + " ms"; };

show_debug_message($"[GMuWebSockets bench] start {uws_get_version()} os={os_type} uws port {uws_port}, GameMaker port {gm_port}");
if (uws_srv <= 0 || gm_srv < 0) array_push(lines, "FAILED: a server did not start");
