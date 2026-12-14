// Footer: network stats + the last error
var _w = display_get_gui_width(), _h = display_get_gui_height();
draw_set_colour(c_black);
draw_set_alpha(0.6);
draw_rectangle(0, _h - 30, _w, _h, false);
draw_set_alpha(1);
if (is_struct(stats))
{
    uws_ui_text(12, _h - 25, $"servers {stats.servers}  |  connections: server {stats.server_connections}, client {stats.client_connections}  |  messages in {stats.messages_in} / out {stats.messages_out}  |  HTTP {stats.http_requests}  |  unread {stats.pending_messages}  |  checks: {global.uws_pass} pass, {global.uws_fail} fail", UWS_COL_DIM);
}
if (global.uws_last_message != "") uws_ui_text(_w - 12, _h - 25, global.uws_last_message, UWS_COL_FAIL, fa_right);
