ctx.alive = false;
if (uws_srv > 0) uws_server_close(uws_srv);
for (var _i = 0; _i < array_length(gm_socks); _i++) network_destroy(gm_socks[_i]);
if (gm_srv >= 0) network_destroy(gm_srv);
buffer_delete(ctx.sbuf);
buffer_delete(ctx.pbuf);
game_set_speed(60, gamespeed_fps);
// the clients are left to uws_shutdown (Game End) or close with their servers
