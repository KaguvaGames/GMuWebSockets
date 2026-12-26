uws_draw_header("Speed test", "GMuWebSockets' server and GameMaker's built-in WebSocket server do the same jobs with the same pretend clients, over 127.0.0.1.");
uws_ui_panel(24, 70, display_get_gui_width() - 48, display_get_gui_height() - 120);
var _y = 84;
if (!finished && job_i < array_length(jobs))
{
    var _j = jobs[job_i];
    uws_ui_text(40, _y, $"running {job_i + 1}/{array_length(jobs)}: {_j.key == "uws" ? "GMuWebSockets" : "GameMaker"} {_j.kind} {_j[$ "n"] ?? ""}   ({fps} frames/s)", UWS_COL_ACCENT);
}
_y += 32;
for (var _i = 0; _i < array_length(order); _i++)
{
    var _r = results[$ order[_i]];
    uws_ui_text(40, _y, order[_i], UWS_COL_TEXT);
    uws_ui_text(480, _y, "GMuWebSockets " + _r.uws, UWS_COL_TEXT);
    uws_ui_text(820, _y, "GameMaker " + _r.gm, UWS_COL_DIM);
    _y += 26;
}
if (finished) uws_ui_text(40, _y + 10, "done: written to gmuws_bench.txt in the save folder", UWS_COL_DIM);
