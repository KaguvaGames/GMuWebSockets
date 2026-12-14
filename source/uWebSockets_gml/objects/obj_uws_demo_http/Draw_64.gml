uws_draw_header("HTTP server", "uws_http_listen + GameMaker's http_get / http_request. Routes: GET /status, POST /echo, /slow (never answered), anything else 404.");
uws_ui_panel(24, 70, 400, 300);
uws_ui_text(40, 84, $"HTTP server #{server}: {base}", UWS_COL_TEXT);
uws_ui_text(40, 108, $"WebSocket + /health: port {ws_port}", UWS_COL_DIM);
uws_ui_text(40, 132, $"WebSocket only: port {ws_only_port}", UWS_COL_DIM);
uws_ui_text(40, 164, "Try it in a browser while this page is open:", UWS_COL_DIM);
uws_ui_text(40, 188, base + "/status", UWS_COL_ACCENT);
if (runner.done && uws_ui_button(40, 300, 170, 40, "GET /status")) get("status", base + "/status?from=button");
uws_draw_log(440, 70, display_get_gui_width() - 464, display_get_gui_height() - 120, "Events and checks", ctx.log);
