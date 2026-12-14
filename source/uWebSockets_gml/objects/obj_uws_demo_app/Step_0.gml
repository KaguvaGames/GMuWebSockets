if (keyboard_check_pressed(vk_escape))
{
    if (room != rm_uws_menu) room_goto(rm_uws_menu);
    else game_end();
}

if (--stats_timer <= 0)
{
    stats = uws_get_stats();
    stats_timer = 15;
}

if (autotest)
{
    // Each page sets global.uws_page_done when its runner finished; 30 s is the page's hard limit
    var _page_over = autotest_index >= 0 && (global.uws_page_done || current_time - autotest_room_start > 30000);
    if (autotest_index < 0) _page_over = (--autotest_timer <= 0);
    if (_page_over)
    {
        if (autotest_index >= 0)
        {
            var _name = room_get_name(room);
            if (!global.uws_page_done) global.uws_autotest_log(_name + ": FAIL page did not finish in 30 s");
            if (!global.uws_page_done) global.uws_fail++;
            screen_save(game_save_id + "gmuws_autotest_" + _name + ".png");
            global.uws_autotest_log($"{_name}: done (pass {global.uws_pass}, fail {global.uws_fail} so far)");
        }
        autotest_index++;
        if (autotest_index < array_length(autotest_rooms))
        {
            global.uws_page_done = false;
            autotest_room_start = current_time;
            room_goto(autotest_rooms[autotest_index]);
        }
        else
        {
            uws_shutdown();
            global.uws_autotest_log($"done pass={global.uws_pass} fail={global.uws_fail} result={global.uws_fail == 0 ? "OK" : "FAILED"}");
            game_end();
        }
    }
}
