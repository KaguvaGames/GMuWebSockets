// Callbacks still queued see alive = false and do nothing; then the buffers can go
ctx.alive = false;
if (server > 0) uws_server_close(server);
uws_terminate(client);
buffer_delete(ctx.sbuf);
buffer_delete(ctx.cbuf);
