/// GMuWebSockets demo app: persistent, owns the footer (stats, last error) and the unattended autotest.

global.uws_last_message = "";
global.uws_pass = 0;
global.uws_fail = 0;
global.uws_page_done = false;
show_debug_message("[GMuWebSockets demo] " + uws_get_version());

stats = undefined;
stats_timer = 0;

// Unattended run (CI / test machines): UWS_AUTOTEST=1 visits every page, each page runs its checks by itself,
// a screenshot of each page is saved, the results go to <save folder>/gmuws_autotest_log.txt, then the game quits.
autotest = UWS_AUTOTEST_BUILD || environment_get_variable("UWS_AUTOTEST") != "";   // the Autotest config: phones have no environment
for (var _i = 1; _i <= parameter_count(); _i++) if (parameter_string(_i) == "-uws_autotest") autotest = true;   // macOS "open" passes no environment
autotest_rooms = [rm_uws_echo, rm_uws_server, rm_uws_pubsub, rm_uws_http, rm_uws_errors];
autotest_index = -1;
autotest_timer = 30;
autotest_room_start = 0;

/// Appends a line to <save folder>/gmuws_autotest_log.txt (show_debug_message does not reach -debugoutput)
global.uws_autotest_log = function(_line)
{
    show_debug_message("[GMuWebSockets check] " + _line);
    var _f = file_text_open_append(game_save_id + "gmuws_autotest_log.txt");
    file_text_write_string(_f, _line);
    file_text_writeln(_f);
    file_text_close(_f);
};
if (autotest && file_exists(game_save_id + "gmuws_autotest_log.txt")) file_delete(game_save_id + "gmuws_autotest_log.txt");
// Speed test (UWS_BENCH=1 or -uws_bench): goes straight to the speed test page, which quits when it is done
bench_group = environment_get_variable("UWS_BENCH");   // "a-uws", "b-gm"...: one group of the speed test
bench = bench_group != "";
if (bench_group == "1") bench_group = "";
for (var _i = 1; _i <= parameter_count(); _i++) if (parameter_string(_i) == "-uws_bench") bench = true;
if (bench) { autotest = false; room_goto(rm_uws_bench); }
global.uws_autotest = autotest;
if (autotest) global.uws_autotest_log("start " + uws_get_version() + " os=" + string(os_type));

// A GML error in a callback would end the run silently: write it to the log first
if (autotest) exception_unhandled_handler(function(_ex)
{
    global.uws_autotest_log("CRASH " + string(_ex.longMessage) + " | " + string(_ex.stacktrace));
    global.uws_autotest_log("done pass=" + string(global.uws_pass) + " fail=" + string(global.uws_fail + 1) + " result=FAILED");
    return 0;
});
