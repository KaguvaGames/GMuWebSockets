/// HTTP server: uws_http_listen answers requests made with GameMaker's own http_get / http_request.
ctx = uws_demo_ctx();
ctx.last_post = undefined;   // what the server saw of the POST
ctx.last_missing = "";       // the unknown path the server answered with 404

var _s = new UwsServerSettings();
_s.host = "127.0.0.1";
_s.request_timeout = 2;      // unanswered requests get 503 after 2 s (see /slow)
server = uws_demo_call(uws_http_listen(_s, method(ctx, function(_r)
{
    if (!alive) return;
    uws_demo_log(self, $"server: {_r.method} {_r.url}{_r.query != "" ? "?" + _r.query : ""} ({_r.body_size} bytes)");
    if (_r.method == "GET" && _r.url == "/status")
    {
        uws_http_respond(_r.request, 200, "Content-Type: application/json\nX-Demo: 1", json_stringify({ ok: true, query: _r.query }));
    }
    else if (_r.method == "POST" && _r.url == "/echo")
    {
        last_post = { header: uws_http_get_header(_r.request, "X-Test"), body: _r.body, type: uws_http_get_header(_r.request, "content-type") };
        uws_http_respond(_r.request, 200, "Content-Type: text/plain", _r.body);
    }
    else if (_r.url == "/slow")
    {
        // never answered: the server sends 503 by itself after request_timeout
    }
    else
    {
        last_missing = _r.url;
        uws_http_respond(_r.request, 404, "Content-Type: text/plain", "not found: " + _r.url);
    }
})), "uws_http_listen");
port = server > 0 ? uws_server_get_port(server) : 0;
base = $"http://127.0.0.1:{port}";

// A WebSocket server that also answers plain HTTP on the same port (/health)
ws_server = uws_server_listen(_s, function(_e) { }, function(_e) { }, function(_e) { });
uws_server_on_request(ws_server, method(ctx, function(_r)
{
    if (alive) uws_http_respond(_r.request, 200, "Content-Type: text/plain", "healthy");
}));
ws_port = uws_server_get_port(ws_server);
// ...and one that does not (plain requests get 426 Upgrade Required)
ws_only = uws_server_listen(_s, function(_e) { }, function(_e) { }, function(_e) { });
ws_only_port = uws_server_get_port(ws_only);

results = {};   // name -> { status, http_status, body }
pending = {};   // http request id -> name
get = function(_name, _url)
{
    pending[$ string(http_get(_url))] = _name;
};

runner = uws_demo_runner(ctx, [
    function()
    {
        uws_demo_check(ctx, "HTTP server listens", server > 0 && port > 0, port);
        get("status", base + "/status?from=demo");
        var _h = ds_map_create();
        _h[? "X-Test"] = "yes";
        _h[? "Content-Type"] = "text/plain";
        pending[$ string(http_request(base + "/echo", "POST", _h, "ping body"))] = "echo";
        ds_map_destroy(_h);
        get("missing", base + "/missing");
        get("slow", base + "/slow");
        get("health", $"http://127.0.0.1:{ws_port}/health");
        get("ws_only", $"http://127.0.0.1:{ws_only_port}/");
        return true;
    },
    function()
    {
        var _names = ["status", "echo", "missing", "health", "ws_only"];
        for (var _i = 0; _i < array_length(_names); _i++) if (!struct_exists(results, _names[_i])) return false;
        var _st = results.status;
        var _json = undefined;
        try { _json = json_parse(_st.body); } catch (_ex) { }
        uws_demo_check(ctx, "GET /status: 200 + JSON", _st.http_status == 200 && is_struct(_json) && _json.ok && _json.query == "from=demo", $"{_st.http_status} {_st.body}");
        uws_demo_check(ctx, "POST /echo: body back", results.echo.http_status == 200 && results.echo.body == "ping body", $"{results.echo.http_status} '{results.echo.body}'");
        uws_demo_check(ctx, "server read the POST header and body", is_struct(ctx.last_post) && ctx.last_post.header == "yes" && ctx.last_post.body == "ping body");
        uws_demo_check(ctx, "unknown path: 404", results.missing.http_status == 404 && ctx.last_missing == "/missing", results.missing.http_status);
        uws_demo_check(ctx, "WebSocket server answers /health", results.health.http_status == 200 && results.health.body == "healthy", results.health.http_status);
        uws_demo_check(ctx, "WebSocket-only server: 426", results.ws_only.http_status == 426, results.ws_only.http_status);
        return true;
    },
    function()
    {
        if (!struct_exists(results, "slow")) return false;
        uws_demo_check(ctx, "unanswered request: 503 after request_timeout", results.slow.http_status == 503, results.slow.http_status);
        uws_demo_check(ctx, "stats count HTTP requests", uws_get_stats().http_requests >= 5);
        global.uws_page_done = true;
        return true;
    },
], 8);
