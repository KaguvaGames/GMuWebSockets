ctx.alive = false;
if (server > 0) uws_server_close(server);
if (ws_server > 0) uws_server_close(ws_server);
if (ws_only > 0) uws_server_close(ws_only);
