uws_draw_header("Pub/sub topics", "Bots send 'join:<room>'; the server subscribes them (uws_subscribe) and publishes to a room (uws_server_publish_text).");
uws_ui_panel(24, 70, 400, 330);
uws_ui_text(40, 84, $"server #{server} on port {port}", UWS_COL_TEXT);
for (var _r = 0; _r < 3; _r++)
{
    uws_ui_text(40, 116 + _r * 26, $"{rooms[_r]}: {uws_server_get_subscriber_count(server, rooms[_r])} subscribers", UWS_COL_DIM);
}
for (var _i = 0; _i < bot_count; _i++)
{
    uws_ui_text(40, 200 + _i * 22, $"bot {_i} in {rooms[_i mod 3]}: {ctx.got[_i]} news, {ctx.got_bin[_i]} binary", ctx.joined[_i] ? UWS_COL_TEXT : UWS_COL_DIM);
}
if (runner.done)
{
    for (var _r = 0; _r < 3; _r++)
    {
        if (uws_ui_button(40 + _r * 125, 340, 115, 40, "to " + rooms[_r])) uws_server_publish_text(server, rooms[_r], "news at " + string(current_time));
    }
}
uws_draw_log(440, 70, display_get_gui_width() - 464, display_get_gui_height() - 120, "Events and checks", ctx.log);
