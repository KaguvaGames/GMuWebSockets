ctx.alive = false;
if (server > 0) uws_server_close(server);
for (var _i = 0; _i < UWS_DEMO_BOTS; _i++) uws_terminate(bots[_i]);
buffer_delete(ctx.rbuf);
