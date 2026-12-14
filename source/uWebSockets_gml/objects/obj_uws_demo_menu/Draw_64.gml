var _w = display_get_gui_width();
uws_ui_text(_w / 2, 60, "GMuWebSockets", UWS_COL_ACCENT, fa_center);
uws_ui_text(_w / 2, 88, uws_get_version(), UWS_COL_DIM, fa_center);
uws_ui_text(_w / 2, 112, "Every page runs a server and its clients inside this game, over 127.0.0.1. Each page tests itself: PASS / FAIL lines.", UWS_COL_TEXT, fa_center);

var _y = 170;
for (var _i = 0; _i < array_length(pages); _i++)
{
    var _p = pages[_i];
    if (uws_ui_button(_w / 2 - 330, _y, 280, 52, string(_i + 1) + ".  " + _p[0])) room_goto(_p[1]);
    draw_set_colour(UWS_COL_DIM);
    draw_text_ext(_w / 2 - 30, _y + 4, _p[2], 20, 600);
    _y += 72;
}
uws_ui_text(_w / 2, _y + 20, "ESC quits.  uWebSockets and uSockets (c) Alex Hultman and contributors, Apache-2.0. Not made or endorsed by uNetworking AB.", UWS_COL_DIM, fa_center);
