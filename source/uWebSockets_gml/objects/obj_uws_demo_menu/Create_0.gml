window_set_caption("GMuWebSockets demo");
global.uws_page_done = false;
pages = [
    ["Echo",             rm_uws_echo,   "A server and a client in this game: text and binary echo, round trip, subprotocol, handshake headers, close codes."],
    ["Server & clients", rm_uws_server, "One server, several bot clients: broadcast, ping, kick (close with a code), terminate, connection count."],
    ["Pub/sub topics",   rm_uws_pubsub, "Bots join rooms (topics); the server publishes to one room; subscribe, unsubscribe, subscriber count."],
    ["HTTP server",      rm_uws_http,   "uws_http_listen answered with GameMaker's http_get / http_request: JSON, POST body, headers, 404, timeout 503."],
    ["Errors",           rm_uws_errors, "What failure looks like: port in use, bad settings, refused, bad URL, wss://, message too big, small buffer."],
    ["Speed test",       rm_uws_bench,  "GMuWebSockets against GameMaker's built-in WebSocket server: round trip, messages per second, sending to 100 and 1,000 clients."],
];
