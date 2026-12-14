ctx.alive = false;
for (var _i = 0; _i < array_length(servers); _i++) uws_server_close(servers[_i]);
for (var _i = 0; _i < array_length(clients); _i++) uws_terminate(clients[_i]);
buffer_delete(ctx.small);
buffer_delete(ctx.big);
