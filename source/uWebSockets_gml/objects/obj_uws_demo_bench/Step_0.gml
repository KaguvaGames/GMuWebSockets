if (finished || uws_srv <= 0 || gm_srv < 0)
{
    if (auto_quit && (finished || current_time > 5000)) game_end();
    exit;
}
if (job_i >= array_length(jobs))
{
    // write the table: one line per case, "case | GMuWebSockets | GameMaker"
    var _f = file_text_open_append(game_save_id + "gmuws_bench.txt");   // one block per group run
    file_text_write_string(_f, $"# {uws_get_version()} os={os_type} group={group == "" ? "all" : group} VM build"); file_text_writeln(_f);
    for (var _i = 0; _i < array_length(order); _i++)
    {
        var _r = results[$ order[_i]];
        var _t = $"{order[_i]} | {_r.uws} | {_r.gm}";
        file_text_write_string(_f, _t); file_text_writeln(_f);
        show_debug_message("[GMuWebSockets bench] RESULT " + _t);
    }
    file_text_close(_f);
    array_push(lines, "done: written to gmuws_bench.txt");
    show_debug_message("[GMuWebSockets bench] done");
    finished = true;
    exit;
}

var _j = jobs[job_i];
var _key = _j.key;
if (!struct_exists(_j, "started"))
{
    _j.started = current_time;
    _j.rnd = 0;
    _j.samples = [];
    _j.call_list = [];
    _j.wait = false;
    _j.t0 = get_timer();
    _j.open0 = ctx.open_n[$ _key];
    ctx.smode = "count";
    ctx.cmode = "count";
    if (_j.kind == "burst") add_clients(_key, _j.n);
    if (_j.kind == "rtt")
    {
        ctx.smode = "echo";
        ctx.cmode = "rtt";
        ctx.samples = [];
        ctx.rtt_left = _j.warm + _j.count;
        ctx.t0 = get_timer();
        uws_send(bots[$ _key][0], ctx.pbuf, 0, 32, true);
    }
}

var _done = false;
switch (_j.kind)
{
    case "connect":
        // add clients CONNECT_PER_FRAME a frame until this server's clients number n
        var _have = array_length(bots[$ _key]);
        if (_have < _j.n) add_clients(_key, min(CONNECT_PER_FRAME, _j.n - _have));
        if (ctx.open_n[$ _key] >= _j.n)
        {
            if (struct_exists(_j, "timed")) record($"Connect {_j.n} clients, 25 a frame", _key, ms(get_timer() - _j.t0));
            _done = true;
        }
        break;
    case "burst":
        if (ctx.open_n[$ _key] - _j.open0 >= _j.n || current_time - _j.started > LIMITS.burst - 100)
        {
            record($"{_j.n} clients connect at once: in after 5 s", _key, $"{ctx.open_n[$ _key] - _j.open0} of {_j.n}");
            _done = true;
        }
        break;
    case "rtt":
        if (ctx.rtt_left <= 0)
        {
            var _s = array_create(_j.count);
            array_copy(_s, 0, ctx.samples, _j.warm, _j.count);
            record("Round trip, 1 client", _key, ms(bench_median(_s)));
            _done = true;
        }
        break;
    case "flood":
        // one client sends FLOOD_COUNT messages of 64 bytes at once; time until the server has all the bytes
        if (!_j.wait)
        {
            ctx.srv_bytes = 0;
            _j.t0 = get_timer();
            var _c = bots[$ _key][0];
            for (var _i = 0; _i < FLOOD_COUNT; _i++) uws_send(_c, ctx.pbuf, 0, 64, true);
            _j.wait = true;
        }
        else if (ctx.srv_bytes >= FLOOD_COUNT * 64)
        {
            if (_j.rnd > 0) array_push(_j.samples, get_timer() - _j.t0);   // round 0 warms up
            _j.wait = false;
            if (++_j.rnd >= _j.rounds)
            {
                record("Messages per second from 1 client", _key, string_format(FLOOD_COUNT / (bench_median(_j.samples) / 1000000), 1, 0));
                _done = true;
            }
        }
        break;
    case "bcast":
        // the server sends 64 bytes to every connected client; time until all of them have it
        if (!_j.wait)
        {
            _j.target = server_count(_key);
            ctx.got = 0;
            _j.t0 = get_timer();
            send_all(_key);
            _j.call_us = get_timer() - _j.t0;
            _j.wait = true;
        }
        else if (ctx.got >= _j.target)
        {
            if (_j.rnd >= 2) { array_push(_j.samples, get_timer() - _j.t0); array_push(_j.call_list, _j.call_us); }   // 2 warm-up rounds
            _j.wait = false;
            if (++_j.rnd >= _j.rounds)
            {
                var _note = _j.target < _j.n ? $" (only {_j.target} connected)" : "";
                record($"Send to {_j.n} clients", _key, ms(bench_median(_j.samples)) + _note);
                record($"Send to {_j.n} clients, server call", _key, ms(bench_median(_j.call_list)));
                _done = true;
            }
        }
        break;
}
if (!_done && current_time - _j.started > LIMITS[$ _j.kind])
{
    switch (_j.kind)
    {
        case "connect": record($"Connect {_j.n} clients, 25 a frame", _key, $"did not finish: {ctx.open_n[$ _key]} of {_j.n} connected in 30 s"); break;
        case "rtt": record("Round trip, 1 client", _key, "did not finish in 30 s"); break;
        case "bcast": record($"Send to {_j.n} clients", _key, $"did not finish: {ctx.got} of {_j[$ "target"] ?? 0} got it in 30 s"); break;
        case "flood": record("Messages per second from 1 client", _key, $"did not finish: {floor(100 * ctx.srv_bytes / (FLOOD_COUNT * 64))}% arrived in 15 s"); break;
    }
    _done = true;
}
if (_done) job_i++;
