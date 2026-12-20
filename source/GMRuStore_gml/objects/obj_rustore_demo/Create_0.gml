/// A small shop: the demo of GMRuStore, and its self-test (-autotest, GMRUSTORE_AUTOTEST=1, or ?autotest=1 in the browser)

// Your own products from RuStore Console go here. The pretend store has these three.
product_ids = ["coins_100", "no_ads", "vip_month"];
products = [];
purchases = [];
coins = 0;
given = {};      // purchase id -> true: goods are given once per purchase
hold_money = false;
message = "";
message_good = true;
busy = 0;        // requests that run
update_text = "Look for an update";
update_ready = false;

/// Shows an answer and counts it
answered = function(_what, _r)
{
    busy = max(0, busy - 1);
    message_good = _r.success;
    message = _what + ": " + (_r.success ? "done" : $"{_r.code_name}. {_r.message}");
};

load_products = function()
{
    busy += 1;
    rustore_pay_get_products(product_ids, function(_r) { answered("Products", _r); products = _r.products; });
};

/// At the start and after each purchase: what did this player pay for, and did they get it?
load_purchases = function()
{
    busy += 1;
    rustore_pay_get_purchases(function(_r)
    {
        busy = max(0, busy - 1);
        if (!_r.success) { message = $"Purchases: {_r.code_name}. {_r.message}"; message_good = false; return; }
        purchases = _r.purchases;
        for (var _i = 0; _i < array_length(purchases); _i++) if (purchases[_i].acknowledgement != RuStoreAcknowledgement.Acknowledged) give(purchases[_i]);
    });
};

/// Gives the goods of a purchase. A game with a server lets the server check the invoice first: see the guide.
give = function(_p)
{
    if (given[$ _p.purchase_id] ?? false) return;
    if (_p.status == RuStorePurchaseStatus.Paid) return; // the money is only held: the demo waits for the button "Take"
    given[$ _p.purchase_id] = true;
    if (_p.product_id == "coins_100") coins += 100 * _p.quantity; // a real game saves here, before the next line
    rustore_pay_acknowledge(_p.purchase_id, function(_r) { });
};

/// Does the player have it? For things that stay: no ads, a subscription
owns = function(_product_id)
{
    for (var _i = 0; _i < array_length(purchases); _i++) if (purchases[_i].product_id == _product_id) return true;
    return false;
};

buy = function(_product_id)
{
    busy += 1;
    rustore_pay_purchase(_product_id, function(_r)
    {
        answered("Purchase", _r);
        load_purchases(); // also after an error: the window may close while the bank still works
    }, { purchase_type: hold_money ? RuStorePurchaseType.TwoStep : RuStorePurchaseType.OneStep });
};

start_shop = function() { products = []; purchases = []; given = {}; coins = 0; update_text = "Look for an update"; update_ready = false; load_products(); load_purchases(); };

rustore_update_set_callback(function(_e)
{
    if (_e.status == RuStoreUpdateStatus.Downloading) update_text = $"Downloading {round(100 * _e.bytes / max(1, _e.total_bytes))} %";
    if (_e.status == RuStoreUpdateStatus.Downloaded) { update_text = "Install the update"; update_ready = true; }
    if (_e.status == RuStoreUpdateStatus.Failed) { update_text = "Look for an update"; message = $"Update failed: {_e.install_error}"; message_good = false; }
});

// -------------------------------------------------------------------------------------------------------- the self-test
autotest = DEMO_AUTOTEST || environment_get_variable("GMRUSTORE_AUTOTEST") != "";
for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("autotest", string(parameter_string(_i))) > 0) autotest = true;
tests = undefined;
log_name = "gmrustore_autotest_log.txt";
shot = 0;
shot_timer = 0;
log_line = function(_line)
{
    show_debug_message("[GMRuStore autotest] " + _line);
    var _f = file_text_open_append(log_name);
    file_text_write_string(_f, _line);
    file_text_writeln(_f);
    file_text_close(_f);
};
window_set_caption("GMRuStore demo");
if (autotest)
{
    if (file_exists(log_name)) file_delete(log_name);
    log_line($"start GMRuStore {rustore_get_version()}, os {os_type}, browser {os_browser}, build type {GM_build_type}");
    // an error ends the run with a FAIL instead of a window that waits for a click
    global.rustore_log_line = log_line;
    exception_unhandled_handler(function(_e)
    {
        global.rustore_log_line("FAIL the game stopped: " + string(_e.longMessage));
        global.rustore_log_line("done RESULT=FAIL");
        return 1;
    });
    tests = new RuStoreTests();
    logged = 0;
    info_logged = 0;
}
else
{
    if (!__rustore_native()) rustore_pretend_start();
    start_shop();
}
