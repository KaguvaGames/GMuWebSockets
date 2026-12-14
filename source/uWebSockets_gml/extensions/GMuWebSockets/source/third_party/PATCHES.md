# Changes to the vendored sources

Vendored as released, minus what the extension never builds (uWebSockets: tests, examples, benchmarks, HTTP/3 headers;
uSockets: TLS, QUIC, io_uring, ASIO and GCD back ends; libuv: docs and tests). Local edits:

| File | Change | Why |
|---|---|---|
| `uWebSockets/src/HttpCache.h:57` | `unsigned long time_ms()` -> `inline unsigned long time_ms()` | A non-inline function in a header: every .cpp that includes `App.h` defines it, so linking two of them fails with a duplicate symbol. |
| `uSockets/src/eventing/epoll_kqueue.c:142` | On kqueue (macOS, iOS), `EV_EOF` counts as an error only on a write filter, not on a read filter. | Upstream closed a socket as soon as kqueue said EOF, before reading what was still in it. A server that sends a WebSocket close frame and then FIN (`uws_close`, `uws_server_close`) was seen by the client as 1006 "connection lost" instead of its close code. The read path now delivers the bytes, then handles `recv() == 0` (FIN) or a `recv()` error as before. A refused connect still arrives as `EV_EOF` on the write filter. |
