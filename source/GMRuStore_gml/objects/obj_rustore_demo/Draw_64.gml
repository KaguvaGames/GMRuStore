var _ww = max(1, (os_browser != browser_not_a_browser) ? browser_width : window_get_width());
var _wh = max(1, (os_browser != browser_not_a_browser) ? browser_height - 5 : window_get_height()); // 5: the page leaves a line under the canvas
if (os_browser != browser_not_a_browser && (window_get_width() != _ww || window_get_height() != _wh)) window_set_size(_ww, _wh);
var _phone = __rustore_native();
if (_phone) // the window's size is not the screen's there; the demo is always sideways
{
    _ww = max(display_get_width(), display_get_height());
    _wh = min(display_get_width(), display_get_height());
}
var _w = clamp(DEMO_H * _ww / _wh, 1180, 1700);
if (_phone) display_set_gui_maximise(_wh / DEMO_H, _wh / DEMO_H, 0, 0); // the whole screen
else display_set_gui_size(_w, DEMO_H);
draw_clear(DEMO_BACK);
var _edge = _phone ? 62 : 20; // phones: keep clear of the camera and the round corners
var _window = rustore_pretend_get_window() != "";
var _pretend = rustore_pretend_is_running();
var _on = busy == 0 && !_window && is_undefined(tests);

// ------------------------------------------------------------------------------------------------------- left: the shop
var _x = _edge;
var _lw = floor((_w - _edge * 2 - 20) * 0.52);
demo_text(_x, 14, "GMRuStore: a small shop", 32);
demo_text(_x, 54, _pretend ? "Pretend store: nothing is bought" : (_phone ? $"RuStore's real SDKs. RuStore app: {rustore_is_store_installed() ? "installed" : "not installed"}" : "No RuStore on this platform"),
    20, _pretend ? DEMO_BAD : DEMO_SOFT, fa_left, _lw);
demo_text(_x + _lw, 18, $"{coins} coins", 28, DEMO_GOOD, fa_right);

for (var _i = 0; _i < 3; _i++)
{
    var _y = 92 + _i * 104;
    demo_card(_x, _y, _lw, 94);
    if (_i >= array_length(products)) { demo_text(_x + 18, _y + 34, (busy > 0) ? "Loading..." : product_ids[_i] + ": RuStore sent nothing about it", 22, DEMO_GREY, fa_left, _lw - 36); continue; }
    var _p = products[_i];
    var _owned = _p.type != RuStoreProductType.Consumable && owns(_p.product_id);
    demo_text(_x + 18, _y + 14, _p.title, 28, DEMO_TEXT, fa_left, _lw - 250);
    demo_text(_x + 18, _y + 52, _p.description, 20, DEMO_SOFT, fa_left, _lw - 250);
    if (demo_button(_x + _lw - 206, _y + 18, 188, 58, _owned ? "You have it" : _p.price_text, _on && !_owned)) buy(_p.product_id);
}
if (demo_button(_x, 408, _lw, 48, hold_money ? "Pay: hold the money, then take it" : "Pay: at once", _on, false)) hold_money = !hold_money;

demo_card(_x, 468, _lw, 190);
demo_text(_x + 18, 478, "Last answer", 20, DEMO_SOFT);
demo_text_wrapped(_x + 18, 506, string_copy(message, 1, 330), 20, message_good ? DEMO_TEXT : DEMO_BAD, _lw - 36);

// ------------------------------------------------------------------------------------------ right: purchases and the rest
var _rx = _x + _lw + 20;
var _rw = _w - _edge - _rx;
demo_card(_rx, 14, _rw, 382);
demo_text(_rx + 18, 24, $"The player's purchases ({array_length(purchases)})", 22, DEMO_SOFT);
for (var _i = 0; _i < min(5, array_length(purchases)); _i++)
{
    var _b = purchases[array_length(purchases) - 1 - _i]; // the newest first
    var _y = 62 + _i * 66;
    var _held = _b.status == RuStorePurchaseStatus.Paid;
    demo_text(_rx + 18, _y, _b.product_id + ((_b.quantity > 1) ? $" x {_b.quantity}" : ""), 24, DEMO_TEXT, fa_left, _rw * 0.5);
    demo_text(_rx + 18, _y + 28, $"{_b.price_text}, {string_lower(_b.status_name)}" + (_b.sandbox ? ", test" : ""), 18, DEMO_SOFT, fa_left, _rw * 0.5);
    if (!_held) continue;
    if (demo_button(_rx + _rw - 218, _y, 98, 48, "Take", _on))
    {
        busy += 1;
        rustore_pay_confirm(_b.purchase_id, function(_r) { answered("Take the money", _r); load_purchases(); });
    }
    if (demo_button(_rx + _rw - 112, _y, 98, 48, "Return", _on, false))
    {
        busy += 1;
        rustore_pay_cancel(_b.purchase_id, function(_r) { answered("Return the money", _r); load_purchases(); });
    }
}
var _bw = (_rw - 10) / 2;
if (demo_button(_rx, 408, _bw, 48, "Rate the game", _on)) { busy += 1; rustore_review_show(function(_r) { answered("Review", _r); }); }
if (demo_button(_rx + _bw + 10, 408, _bw, 48, update_text, _on))
{
    busy += 1;
    if (update_ready) { update_ready = false; update_text = "Look for an update"; rustore_update_install(RuStoreUpdateType.Flexible, function(_r) { answered("Install", _r); }); }
    else rustore_update_check(function(_r)
    {
        answered("Update", _r);
        if (!_r.available) { if (_r.success) message = "Update: this is the newest version"; return; }
        busy += 1;
        rustore_update_start(RuStoreUpdateType.Flexible, function(_r) { answered("Download", _r); });
    });
}
if (demo_button(_rx, 468, _bw, 48, "Where from?", _on, false)) { busy += 1; rustore_referrer_get(function(_r) { answered("Referrer", _r); if (_r.success) message = "Referrer: " + (_r.found ? _r.referrer : "none"); }); }
if (demo_button(_rx + _bw + 10, 468, _bw, 48, "Can we pay?", _on, false)) { busy += 1; rustore_pay_check(function(_r) { answered("Payments", _r); }); }
if (demo_button(_rx, 528, _bw, 48, "Load again", _on, false)) { load_products(); load_purchases(); }
if (demo_button(_rx + _bw + 10, 528, _bw, 48, "Open RuStore", _on, false)) { if (rustore_is_store_installed()) rustore_open_store(); else rustore_open_store_download_page(); }
if (demo_button(_rx, 588, _rw, 48, !rustore_pretend_is_allowed() ? "No pretend store in packages" : (_pretend ? "End the pretend store" : "Start the pretend store"), _on && rustore_pretend_is_allowed(), false))
{
    if (_pretend) rustore_pretend_stop(); else rustore_pretend_start({ referrer: "source=demo" });
    start_shop();
}
if (!is_undefined(tests) && shot == 0) demo_text(_w / 2, 668, "self-test running", 18, DEMO_SOFT, fa_center);
rustore_pretend_draw();
