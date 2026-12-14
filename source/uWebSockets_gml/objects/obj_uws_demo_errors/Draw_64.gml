uws_draw_header("Errors", "Every failure the page provokes, with the code it returns or the on_close it gets. Nothing here should crash or hang.");
if (runner.done && uws_ui_button(24, 70, 170, 40, "Run again")) room_restart();
uws_draw_log(24, 124, display_get_gui_width() - 48, display_get_gui_height() - 174, "Checks", ctx.log);
