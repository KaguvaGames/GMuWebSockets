uws_draw_header("Server & clients", "One server and five bot clients. The page broadcasts, kicks one bot, terminates one, lets one leave, then closes the server.");
uws_ui_panel(24, 70, 400, 300);
uws_ui_text(40, 84, server > 0 ? $"server #{server} on port {port}: {uws_server_get_connection_count(server)} connections" : "server closed", UWS_COL_TEXT);
var _states = ["Closed", "Connecting", "Open", "Closing"];
for (var _i = 0; _i < UWS_DEMO_BOTS; _i++)
{
    var _st = uws_get_state(bots[_i]);
    uws_ui_text(40, 116 + _i * 24, $"bot {_i}: {_states[_st]}   text {ctx.bot_text[_i]}  binary {ctx.bot_bin[_i]}", _st == UwsConnectionState.Open ? UWS_COL_PASS : UWS_COL_DIM);
}
if (runner.done && uws_ui_button(40, 300, 170, 40, "Run again")) room_restart();
uws_draw_log(440, 70, display_get_gui_width() - 464, display_get_gui_height() - 120, "Events and checks", ctx.log);
