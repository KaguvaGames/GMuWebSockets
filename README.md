# GMuWebSockets

GMuWebSockets is a GameMaker extension built on [uWebSockets](https://github.com/uNetworking/uWebSockets) (v20.81.0) and
[uSockets](https://github.com/uNetworking/uSockets) (v0.8.8). Use it to make a GameMaker game a WebSocket server, a
WebSocket client, a pub/sub hub or a small HTTP server. It is meant for dedicated servers and for games that talk to web
services.

- **WebSocket server:** listen on a port, accept connections, send text or binary, broadcast, kick, close.
- **Pub/sub topics:** subscribe connections to topics and publish to every subscriber, using uWebSockets' own topic tree.
- **HTTP server:** answer requests (method, URL, query, headers, body) from GML. It runs alone or next to a WebSocket
  server on the same port (`uws_server_on_request`).
- **WebSocket client:** connect to any `ws://` server, with custom headers, subprotocol, connect timeout and payload
  limit. uWebSockets has no client, so the extension has its own RFC 6455 client on uSockets.
- **No TLS:** `wss://` and HTTPS are not supported (the build has no OpenSSL). Put the server behind a TLS proxy
  (nginx, Caddy, a Kubernetes ingress) for `wss://`.

## When to use it

**A good choice for:**

- Game servers that many players join at once: in our test on Windows all 100 got in, and none with GameMaker's own server.
- Lots of small messages: it took about 47,000 a second from one client on our Windows PC.
- A small web server inside your game, for status pages or requests, on the same port.

**Better with something else:**

- A few friends in one game: GameMaker's own WebSocket server is built in, and a message there and back took 1.9 ms with both.
- Browser games and safe wss:// links: it has no web version, and wss:// needs another program in front of the server.
- 1,000 clients inside one test game on Windows: our test never finished there with either server, so test big servers on Linux.

## How it works

- All networking runs on one background thread (the uSockets event loop). GML calls never block on the network: they
  check their arguments, queue the work for the loop and return.
- **Events reach GML through callbacks.** Each callback (`on_open`, `on_message`, `on_close`, `on_request`) is a GML
  function. The extension queues it and GameMaker calls it at the start of the next frame, on the game thread. No
  polling function is needed. Callbacks get one struct argument (`UwsOpenEvent`, `UwsMessageEvent`, `UwsCloseEvent`,
  `UwsHttpRequest`).
- **Handles** (servers, connections, messages, requests) are integers greater than 0. A function that fails returns a
  negative `UwsError` code, and `uws_last_error()` gives a readable reason.
- **Text messages** come as `event.text`. **Binary messages** come as a handle in `event.message` (`event.size`
  bytes). Copy one into your own buffer with `uws_message_read(message, buffer, offset)`. A message nobody reads is
  freed after 10 seconds.
- **HTTP requests** must be answered with `uws_http_respond` / `uws_http_respond_buffer`. A request with no answer
  after `request_timeout` seconds gets a 503.
- Bind callbacks to a struct, not an instance, if the instance may be destroyed first. The demo uses a context struct
  with an `alive` flag (see `uws_demo_ctx` in `scripts/scr_uws_demo`).
- Call `uws_shutdown()` when the game ends (the demo's persistent object does it in Clean Up). It closes everything,
  without firing callbacks, and stops the thread.

## Quick start

```gml
// Echo server on port 9001
var _settings = new UwsServerSettings();   // every field is optional: set only what you need
_settings.port = 9001;
server = uws_server_listen(_settings,
    function(_e) { show_debug_message("open " + string(_e.connection) + " from " + _e.address); },
    function(_e) {
        if (!_e.binary) uws_send_text(_e.connection, _e.text);
    },
    function(_e) { show_debug_message("close " + string(_e.code) + " " + _e.reason); });
if (server < 0) show_debug_message("listen failed: " + uws_last_error());

// Client (undefined = default settings, or pass a new UwsClientSettings())
client = uws_client_connect("ws://127.0.0.1:9001/chat", undefined,
    function(_e) { uws_send_text(_e.connection, "hello"); },
    function(_e) { show_debug_message("got " + _e.text); },
    function(_e) { show_debug_message("closed " + string(_e.code)); });

// Pub/sub: in the server's on_open
uws_subscribe(_e.connection, "lobby");
uws_server_publish_text(server, "lobby", "someone joined");

// HTTP
var _http = new UwsServerSettings();
_http.port = 8080;
http = uws_http_listen(_http, function(_r) {
    if (_r.url == "/status") uws_http_respond(_r.request, 200, "Content-Type: application/json", "{\"ok\":true}");
    else uws_http_respond(_r.request, 404, "", "not found");
});
```

## API

The full reference, generated from the spec, is in [docs/extgen_docs.js](docs/extgen_docs.js) (GML JSDoc). An overview:

| Group | Functions |
|---|---|
| General | `uws_get_version`, `uws_last_error`, `uws_get_stats`, `uws_shutdown` |
| Servers | `uws_server_listen`, `uws_http_listen`, `uws_server_on_request`, `uws_server_close`, `uws_server_get_port`, `uws_server_get_connection_count`, `uws_server_broadcast`, `uws_server_broadcast_text` |
| Pub/sub | `uws_subscribe`, `uws_unsubscribe`, `uws_is_subscribed`, `uws_server_publish`, `uws_server_publish_text`, `uws_server_get_subscriber_count` |
| Client | `uws_client_connect` |
| Connections (server or client) | `uws_send`, `uws_send_text`, `uws_ping`, `uws_close`, `uws_terminate`, `uws_get_state`, `uws_get_kind`, `uws_get_server`, `uws_get_address`, `uws_get_buffered_amount` |
| Binary messages | `uws_message_read`, `uws_message_free` |
| HTTP | `uws_http_respond`, `uws_http_respond_buffer`, `uws_http_read_body`, `uws_http_get_header` |

Server settings (`UwsServerSettings`, all optional): `port` (0 = any free port, read it with `uws_server_get_port`),
`host` (`""` or `"0.0.0.0"` = every interface, IPv4 and IPv6; `"127.0.0.1"` = this machine only), `path`,
`max_payload`, `idle_timeout` (0, or 8 to 960 seconds), `max_backpressure`, `close_on_backpressure_limit`,
`send_pings`, `max_body`, `request_timeout`.

Things to know:

- `uws_close` takes a code of 1000 or 3000 to 4999 and a reason of at most 123 bytes. The other codes are reserved for
  the protocol.
- If a client sends a message larger than the server's `max_payload`, uWebSockets drops the connection without a close
  frame. The server's `on_close` gets 1009 (`MessageTooBig`); the client sees 1006.
- If a server sends a message larger than the client's `max_payload`, the client closes with 1009.
- A WebSocket server with no `on_request` answers plain HTTP requests with 426 Upgrade Required.
- Create settings with `new UwsServerSettings()` / `new UwsClientSettings()` (or pass `undefined`). A plain `{ port: 9001 }`
  struct fails, because the other fields are missing.
- HTTP response headers are one string, one `Name: value` per line (`"Content-Type: text/plain\nX-Demo: 1"`).
- **Android blocks plain `http://` in GameMaker's own `http_get` / `http_request`** unless the game's manifest allows
  cleartext traffic (they report a 404). The extension's own `ws://` client and its servers are not affected.
- `uws_server_publish` returns how many subscribers the topic had.

## Platforms

| Platform | Library | Status |
|---|---|---|
| Windows x64 | `GMuWebSockets.dll` (libuv event loop) | Built and verified: demo autotest 79/79 on the Windows PC, runtime 2024.14.4.268, 2026-12-09 |
| macOS (arm64 + x86_64) | `libGMuWebSockets.dylib` (kqueue) | Built and verified: demo autotest 79/79 on the Mac mini, 2026-12-09 |
| Linux x64 | `libGMuWebSockets.so` (epoll), no OpenSSL dependency, needs glibc 2.34+ (Ubuntu 22.04 or newer) | Built in an Ubuntu 22.04 environment and verified: demo autotest 79/79 on Ubuntu 24.04 (three runs), 2026-12-11 |
| Android (arm64-v8a, armeabi-v7a, x86_64) | `AndroidSource/libs/<abi>/libGMuWebSockets.so` (epoll), 16 KB page-aligned | Built with NDK r27c, 2026-12-09. arm64-v8a verified: demo autotest 79/79 on an Android 15 emulator (2026-12-12) and on a real Pixel 9, Android 17 (2026-12-22). armeabi-v7a and x86_64 have not been run. |
| iOS (device arm64, simulator arm64 + x86_64) | `iOSSourceFromMac/GMuWebSockets.xcframework` (static, kqueue) | Built with Xcode on the Mac, 2026-12-09. Verified on a real iPhone 13: demo autotest 79/79. |

The built libraries for every platform above are in the extension folder. Rebuild them as below after changing
the native code.

## Speed

Measured 2026-12-26 on one computer over 127.0.0.1 with pretend clients (GMuWebSockets clients in the same game), so
the clients' own work is in both columns. "GameMaker" is its built-in WebSocket server
(`network_create_server_raw(network_socket_ws, ...)`) doing the same job. VM builds (not YYC); the median of several
rounds after warm-up. Windows PC: runtime 2024.14.4. Linux: an Ubuntu 24.04 virtual machine on that PC.

| Case | GMuWebSockets | GameMaker |
|---|---|---|
| Round trip, 1 client (Windows PC) | 1.9 ms | 1.9 ms |
| Messages a second from 1 client (Windows PC) | 47,606 | no result |
| Messages a second from 1 client (Linux VM) | 30,631 | 5% arrived in 15 s |
| 100 clients connect at once (Windows PC) | 100 of 100 in | 0 of 100 in |
| Send to 100 clients (Windows PC) | 7.0 ms | 3.6 ms |
| Connect 1,000 clients, 25 a frame (Linux VM) | 1.1 s | 359 of 1,000 in 30 s |
| Send to 1,000 clients (Linux VM) | 75 ms | 45 ms, to 359 only |

Lower is better for times, higher for messages a second.

- Both servers hand their events to GML once per frame, so a round trip is about two frames. The test turns vsync off
  and asks for 1,000 frames a second; on the Linux VM frames stayed near 60 a second, so its round trip is 36-37 ms
  for both servers.
- Sending to 100 clients takes GameMaker 1.9 ms of game time (one `network_send_raw` per client) against 0.02 ms for
  `uws_server_broadcast`, which sends on the network thread. The delivery time above is longer for GMuWebSockets on
  the Windows PC; part of it is the next frame, when the clients' events arrive.
- Both columns use GMuWebSockets clients inside the same game. The game stopped twice during GameMaker's runs,
  and the cause is not known: GameMaker's server or those clients.
- GameMaker's server accepted only part of the clients that connected quickly and lost or stalled on a burst of
  20,000 messages of 64 bytes. With `max_client` 1,024 or more the Windows runner closed the game.
- **Limit: 1,000 clients inside one game on Windows never finished, with either server; the cause is not known.**
  The game hung after 25 clients (the test or GMuWebSockets' clients on Windows). The Linux rows stand in for it.
- On Linux a test with 1,000 clients and 1,000 server connections in one game needs `ulimit -n 8192` (the usual limit
  is 1,024 open files).

To repeat it: the demo's **Speed test** page, or `UWS_BENCH=1` (everything) or `UWS_BENCH=<group>-<uws|gm>` (one
group, groups a-e, see `obj_uws_demo_bench`) in the environment, which runs it and quits. Results go to
`gmuws_bench.txt` in the save folder. `tools/windowspc/uws_bench.ps1` runs each group in a fresh game.

## Building

The native code is in `source/uWebSockets_gml/extensions/GMuWebSockets/source`:

- `spec.gmidl`: the API spec. `src/native/*.cpp`: our code (`uws_core`, `uws_client`, `GMuWebSockets_native`).
- `code_gen/`, the GML wrappers and the function list in `GMuWebSockets.yy` are generated by **extgen** from the spec.
  Never edit them by hand: change `spec.gmidl` or `src/`, then run `extgen --config config.json` (on a copy if your
  extgen is newer, since newer versions rewrite the CMake files).
- `third_party/`: uWebSockets, uSockets and (Windows only) libuv, built from source into the extension's own library
  with `LIBUS_NO_SSL`, `UWS_NO_ZLIB` and `UWS_HTTPRESPONSE_NO_WRITEMARK`. Our small edits to them are listed in
  [third_party/PATCHES.md](source/uWebSockets_gml/extensions/GMuWebSockets/source/third_party/PATCHES.md).

CMake presets (run in that folder, with CMake 3.25+ and Ninja):

```
cmake --preset win-x64-release      && cmake --build --preset win-x64-release       # Visual Studio 2022
cmake --preset macos-release        && cmake --build --preset macos-release         # universal dylib
cmake --preset ios-xcframework-native-release && cmake --build out/build/ios-xcframework-native-release --config Release --target package_ios_xcframework
cmake --preset linux-clang-x64-release && cmake --build --preset linux-clang-x64-release
cmake --preset android-arm64-v8a-release && cmake --build --preset android-arm64-v8a-release   # ANDROID_NDK_HOME set
```

Each build copies its library next to `GMuWebSockets.yy` (Android: `AndroidSource/libs`, iOS: `iOSSourceFromMac`), where
the extension expects it. `tools/windowspc/build_android.ps1 -Ndk <ndk>` builds the three Android ABIs.

## Demo and autotest

The project `source/uWebSockets_gml/uWebSockets.yyp` has one room per feature: echo (server and client), server
(several bots, kick, terminate, server close), pub/sub (topics, publish counts), HTTP (routes, POST bodies, timeouts,
WebSocket + HTTP on one port) and errors (bad arguments, refused and unresolvable hosts, oversized messages).

Everything runs over local loopback. Run the game normally to click through the rooms, or unattended:

- set the environment variable `UWS_AUTOTEST=1`, or pass `-uws_autotest` on the command line (macOS `open` passes no
  environment);
- or build the `Autotest` configuration (phones have no environment): the autotest then starts by itself;
- the demo then walks every room, checks each step and quits. It writes `gmuws_autotest_log.txt` (one PASS/FAIL line per
  check and a final `done pass=N fail=M result=OK|FAILED`) and a screenshot per room
  (`gmuws_autotest_<room>.png`) to the game's save folder. The names have a prefix because every game run by the macOS
  YoYo runner shares one save folder.

Scripts used for verification: `tools/windowspc/` (build the DLL, build with Igor and run the autotest as a scheduled
task on a Windows machine), `tools/mac/run_autotest.sh` (build the dylib, Igor mac build, run in the YoYo runner) and
`tools/android/build_apk.ps1 -Config Autotest` (demo APK, signed with the debug key).

## Support

GMuWebSockets is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licenses

- GMuWebSockets: free to use, also in games you sell. Your game's credits must say "Uses GMuWebSockets by Kaguva Games". See [LICENSE](LICENSE).
- uWebSockets and uSockets: Apache License 2.0 (`third_party/uWebSockets/LICENSE`, `third_party/uSockets/LICENSE`).
- libuv: MIT (`third_party/libuv/LICENSE`).
