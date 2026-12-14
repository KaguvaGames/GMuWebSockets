uws_draw_header("Echo", "A server and a client in this game. The page tests itself first; then the buttons send more.");
uws_ui_panel(24, 70, 400, 300);
uws_ui_text(40, 84, $"server #{server} on port {port}", UWS_COL_TEXT);
uws_ui_text(40, 108, url, UWS_COL_DIM);
var _states = ["Closed", "Connecting", "Open", "Closing"];
var _st = uws_get_state(client);
uws_ui_text(40, 132, $"client #{client}: {_states[_st]}", _st == UwsConnectionState.Open ? UWS_COL_PASS : UWS_COL_DIM);
uws_ui_text(40, 156, ctx.rtt >= 0 ? $"last round trip: {ctx.rtt} ms" : "", UWS_COL_DIM);
if (runner.done && _st == UwsConnectionState.Open)
{
    if (uws_ui_button(40, 200, 170, 40, "Send text")) send_text("hello at " + string(current_time));
    if (uws_ui_button(224, 200, 170, 40, "Send 64 KB")) send_binary(65536, irandom(255));
    if (uws_ui_button(40, 252, 170, 40, "Close (1000)")) uws_close(client, 1000, "button");
}
if (runner.done && uws_ui_button(224, 252, 170, 40, "Run again")) room_restart();
uws_draw_log(440, 70, display_get_gui_width() - 464, display_get_gui_height() - 120, "Events and checks", ctx.log);
