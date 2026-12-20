if (keyboard_check_pressed(vk_escape) && os_browser == browser_not_a_browser) game_end();
if (is_undefined(tests)) exit;

// the self-test: log every check as it comes, then take pictures of the demo in its states
if (shot == 0)
{
    var _done = tests.step();
    for (; logged < array_length(tests.list); logged++)
    {
        var _c = tests.list[logged];
        log_line((_c.pass ? "PASS " : "FAIL ") + _c.name + ((_c.detail != "") ? $"  ({_c.detail})" : ""));
    }
    for (; info_logged < array_length(tests.info); info_logged++) log_line("INFO " + tests.info[info_logged]);
    if (_done)
    {
        shot = 1;
        shot_timer = 0;
        rustore_pretend_start();
        start_shop();
    }
    exit;
}
shot_timer++;
var _save = function(_name)
{
    if (os_browser != browser_not_a_browser || os_type == os_android) log_line($"SHOT {_name}"); // taken from outside
    else screen_save($"gmrustore_autotest_{_name}.png");
};
// phones need longer: the picture is taken over the network
var _wait = (os_type == os_android && os_browser == browser_not_a_browser) ? 480 : 40;
if (shot < 10 && !rustore_pretend_is_running()) shot = 10;
switch (shot)
{
    case 1: if (shot_timer == _wait) _save("1_shop"); if (shot_timer == _wait * 1.5) { hold_money = true; buy("coins_100"); } if (shot_timer == _wait * 2) { _save("2_window"); } if (shot_timer == _wait * 3) { rustore_pretend_answer(RuStorePretendAnswer.Yes); shot = 2; shot_timer = 0; } break;
    case 2: if (shot_timer == _wait) { hold_money = false; buy("no_ads"); } if (shot_timer == _wait + 20) rustore_pretend_answer(RuStorePretendAnswer.Yes); if (shot_timer == _wait * 2 + 20) _save("3_bought"); if (shot_timer == _wait * 3) { shot = 10; } break;
    case 10:
        var _failed = tests.failed();
        var _total = array_length(tests.list);
        log_line($"checks: {_total - _failed} passed, {_failed} failed, {_total} total");
        log_line((_failed == 0) ? "done RESULT=PASS" : "done RESULT=FAIL");
        message = $"Self-test: {_total - _failed} passed, {_failed} failed";
        message_good = _failed == 0;
        shot = 11;
        shot_timer = 0;
        break;
    case 11:
        if (shot_timer < 10) break;
        if (os_type != os_android && os_browser == browser_not_a_browser) game_end();
        tests = undefined;
        break;
}
