// Async HTTP: GameMaker's own HTTP client talking to the extension's server
var _id = string(async_load[? "id"]);
if (!struct_exists(pending, _id)) exit;
if (async_load[? "status"] == 1) exit;   // still downloading
var _name = pending[$ _id];
struct_remove(pending, _id);
var _r = { status: async_load[? "status"], http_status: async_load[? "http_status"], body: async_load[? "result"] };
if (!is_string(_r.body)) _r.body = "";
results[$ _name] = _r;
uws_demo_log(ctx, $"client: {_name} -> HTTP {_r.http_status} '{string_copy(_r.body, 1, 60)}'");
