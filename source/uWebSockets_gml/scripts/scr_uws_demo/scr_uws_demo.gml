// GMuWebSockets demo: shared UI (Draw GUI only), event log, test checks and the step runner the pages use.
//
// Every page runs on this one machine over loopback: it starts its own server(s) on a free port (port 0) and connects
// its own clients to them, so the demo needs no network and no second game.
// Callbacks are bound to a plain struct (`ctx`), not to the page instance: an event can still arrive on the frame
// after the page left (a close, say), and a struct stays valid where a destroyed instance would not.

#macro UWS_AUTOTEST_BUILD false
#macro Autotest:UWS_AUTOTEST_BUILD true
#macro UWS_COL_BG       make_colour_rgb(22, 24, 30)
#macro UWS_COL_PANEL    make_colour_rgb(34, 38, 48)
#macro UWS_COL_BTN      make_colour_rgb(52, 58, 72)
#macro UWS_COL_BTN_HOT  make_colour_rgb(70, 80, 100)
#macro UWS_COL_ACCENT   make_colour_rgb(80, 200, 160)
#macro UWS_COL_TEXT     make_colour_rgb(230, 232, 238)
#macro UWS_COL_DIM      make_colour_rgb(140, 146, 160)
#macro UWS_COL_PASS     make_colour_rgb(110, 220, 120)
#macro UWS_COL_FAIL     make_colour_rgb(255, 100, 90)

function uws_ui_text(_x, _y, _text, _col = UWS_COL_TEXT, _halign = fa_left)
{
    draw_set_halign(_halign);
    draw_set_valign(fa_top);
    draw_set_colour(_col);
    draw_text(_x, _y, _text);
    draw_set_halign(fa_left);
}

function uws_ui_panel(_x, _y, _w, _h)
{
    draw_set_colour(UWS_COL_PANEL);
    draw_set_alpha(0.92);
    draw_rectangle(_x, _y, _x + _w, _y + _h, false);
    draw_set_alpha(1);
}

/// A button; returns true on the frame it is clicked
function uws_ui_button(_x, _y, _w, _h, _label, _on = false)
{
    var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
    var _hot = point_in_rectangle(_mx, _my, _x, _y, _x + _w, _y + _h);
    draw_set_colour(_on ? UWS_COL_ACCENT : (_hot ? UWS_COL_BTN_HOT : UWS_COL_BTN));
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 8, 8, false);
    uws_ui_text(_x + _w / 2, _y + (_h - string_height("A")) / 2, _label, _on ? c_black : UWS_COL_TEXT, fa_center);
    return _hot && mouse_check_button_pressed(mb_left);
}

function uws_draw_header(_title, _help)
{
    uws_ui_text(24, 14, _title, UWS_COL_ACCENT);
    uws_ui_text(24, 38, _help, UWS_COL_DIM);
    if (os_type == os_ios || os_type == os_android)   // no ESC key there: a button
    {
        var _bx = display_get_gui_width() - 190;
        draw_set_alpha(0.25);
        draw_roundrect(_bx, 4, _bx + 182, 50, false);
        draw_set_alpha(1);
        uws_ui_text(_bx + 91, 14, "Back to menu", UWS_COL_DIM, fa_center);
        if (mouse_check_button_pressed(mb_left) && point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _bx, 0, _bx + 190, 54)) room_goto(rm_uws_menu);
    }
    else uws_ui_text(display_get_gui_width() - 24, 14, "ESC: back to the menu", UWS_COL_DIM, fa_right);
}

/// Draws the last lines of a log (array of strings) in a panel
function uws_draw_log(_x, _y, _w, _h, _title, _log)
{
    uws_ui_panel(_x, _y, _w, _h);
    uws_ui_text(_x + 10, _y + 8, _title, UWS_COL_ACCENT);
    var _lines = floor((_h - 40) / 20);
    var _n = array_length(_log);
    var _start = max(0, _n - _lines);
    for (var _i = _start; _i < _n; _i++)
    {
        var _l = _log[_i];
        var _col = string_pos("FAIL", _l) == 1 ? UWS_COL_FAIL : (string_pos("PASS", _l) == 1 ? UWS_COL_PASS : UWS_COL_TEXT);
        uws_ui_text(_x + 10, _y + 34 + (_i - _start) * 20, _l, _col);
    }
}

/// A new callback context: the struct every callback of a page is bound to
function uws_demo_ctx()
{
    return { log: [], alive: true };
}

function uws_demo_log(_ctx, _line)
{
    array_push(_ctx.log, _line);
    if (array_length(_ctx.log) > 200) array_delete(_ctx.log, 0, 1);
    show_debug_message("[GMuWebSockets demo] " + _line);
}

/// Records a test result (shown on the page, written to the autotest log)
function uws_demo_check(_ctx, _name, _ok, _detail = "")
{
    _ok = bool(_ok);
    if (_ok) global.uws_pass++; else global.uws_fail++;
    var _line = (_ok ? "PASS " : "FAIL ") + _name + (_detail != "" ? "  [" + string(_detail) + "]" : "");
    uws_demo_log(_ctx, _line);
    if (global.uws_autotest) global.uws_autotest_log(room_get_name(room) + ": " + _line);
}

/// Logs a failed uws_* call (negative result) in the footer; returns the result
function uws_demo_call(_result, _what)
{
    if (is_numeric(_result) && _result < 0)
    {
        global.uws_last_message = _what + " failed (" + string(_result) + "): " + uws_last_error();
        show_debug_message("[GMuWebSockets demo] " + global.uws_last_message);
    }
    return _result;
}

/// Step runner: an array of functions run one after the other. A step returns true when it is done; a step that is
/// not done after `_timeout` seconds fails and the runner moves on.
function uws_demo_runner(_ctx, _steps, _timeout = 5)
{
    return { ctx: _ctx, steps: _steps, index: 0, started: current_time, timeout: _timeout * 1000, done: false };
}

function uws_demo_runner_step(_r)
{
    if (_r.done) return true;
    if (_r.index >= array_length(_r.steps))
    {
        _r.done = true;
        return true;
    }
    if (_r.steps[_r.index]())
    {
        _r.index++;
        _r.started = current_time;
    }
    else if (current_time - _r.started > _r.timeout)
    {
        uws_demo_check(_r.ctx, "step " + string(_r.index + 1) + " finished in time", false, "timed out");
        _r.index++;
        _r.started = current_time;
    }
    return false;
}

/// A buffer filled with a recognisable pattern (byte i = (i * 7 + _seed) mod 256)
function uws_demo_pattern(_size, _seed)
{
    var _b = buffer_create(max(1, _size), buffer_fixed, 1);
    for (var _i = 0; _i < _size; _i++) buffer_poke(_b, _i, buffer_u8, (_i * 7 + _seed) & 255);
    return _b;
}

/// true when `_b` holds the pattern of uws_demo_pattern(_size, _seed) in its first _size bytes
function uws_demo_pattern_ok(_b, _size, _seed)
{
    if (buffer_get_size(_b) < _size) return false;
    for (var _i = 0; _i < _size; _i++)
    {
        if (buffer_peek(_b, _i, buffer_u8) != ((_i * 7 + _seed) & 255)) return false;
    }
    return true;
}
