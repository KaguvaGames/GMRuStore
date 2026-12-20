// GMRuStore_pretend: a pretend store, to build and test a shop without an account, a phone or the RuStore app.
// Nothing is bought and nothing leaves the game. It forgets everything when the game closes. Every result has
// pretend = true, and a red mark stays on the screen.
//
// A game that is sent to players can't start it by accident: rustore_pretend_start works only when you press Run or Debug
// in GameMaker. To use it in a package for your testers, make a configuration for them and write in a script:
//     #macro Testers:RUSTORE_PRETEND_IN_PACKAGES true
// Packages made with any other configuration still refuse.

#macro RUSTORE_PRETEND_IN_PACKAGES false

/// What the player does in the pretend windows
enum RuStorePretendAnswer { Yes, No, Fail }

/// @desc May the pretend store run in this build?
/// @returns {Bool}
function rustore_pretend_is_allowed() { return GM_build_type == "run" || debug_mode || RUSTORE_PRETEND_IN_PACKAGES; }

/// @ignore
function __rustore_pretend_default_products()
{
    static _p = [
        { product_id: "coins_100", type: RuStoreProductType.Consumable, title: "100 coins", description: "A bag of coins", price: 9900 },
        { product_id: "no_ads", type: RuStoreProductType.NonConsumable, title: "No ads", description: "Removes the ads for ever", price: 29900 },
        { product_id: "vip_month", type: RuStoreProductType.Subscription, title: "VIP", description: "Double coins every day", price: 19900 }
    ];
    return _p;
}

/// @desc Starts the pretend store, or starts it anew. From now on all rustore_ functions use it, also on Android.
/// @param {Struct} _options { products : [{ product_id, type, title, description, price (kopecks) }], store_installed, logged_in,
/// update : { version_name, version_code, file_size, whats_new } or undefined for none, config : { key: "text" }, referrer : "text" }
/// @returns {Bool} false = not allowed in this build
function rustore_pretend_start(_options = {})
{
    if (!rustore_pretend_is_allowed())
    {
        show_debug_message("GMRuStore: the pretend store does not run in packages (see RUSTORE_PRETEND_IN_PACKAGES)");
        return false;
    }
    var _p = {
        products: __rustore_pretend_default_products(),
        store_installed: true,
        logged_in: true,
        update: { version_name: "2.0", version_code: 200, file_size: 48000000, whats_new: "A new world" },
        config: { welcome: "Hello from the pretend store", double_coins: "true", max_lives: "5" },
        referrer: "",
        purchases: [],
        next_id: 1,
        fail_next: RuStoreError.None,
        config_started: false,
        update_status: RuStoreUpdateStatus.Unknown,
        update_bytes: 0,
        update_silent: false,
        window: undefined // { kind, answer, purchase }
    };
    var _names = struct_get_names(_options);
    for (var _i = 0; _i < array_length(_names); _i++)
    {
        if (!array_contains(["products", "store_installed", "logged_in", "update", "config", "referrer"], _names[_i]))
            throw ($"rustore_pretend_start: unknown option '{_names[_i]}'");
        _p[$ _names[_i]] = _options[$ _names[_i]];
    }
    rustore_pretend_stop();
    var _s = __rustore_state();
    _s.pretend = _p;
    _s.busy = {};
    _s.config = {};
    show_debug_message("GMRuStore: PRETEND STORE. Nothing is bought.");
    return true;
}

/// @desc Ends the pretend store. An open window counts as closed by the player.
function rustore_pretend_stop()
{
    var _s = __rustore_state();
    if (is_undefined(_s.pretend)) return;
    rustore_pretend_answer(RuStorePretendAnswer.No);
    _s.pretend = undefined;
    _s.busy = {};
    _s.config = {};
}

/// @returns {Bool}
function rustore_pretend_is_running() { return __rustore_pretends(); }

/// @desc Changes the pretend phone or player while it runs: "store_installed", "logged_in", "update", "config", "referrer".
/// @param {String} _name
/// @param {Any} _value
function rustore_pretend_set(_name, _value)
{
    var _p = __rustore_state().pretend;
    if (is_undefined(_p)) return;
    if (!array_contains(["store_installed", "logged_in", "update", "config", "referrer"], _name)) throw ($"rustore_pretend_set: there is no '{_name}'");
    _p[$ _name] = _value;
}

/// @desc The next request fails with this error: to see how the game takes it.
/// @param {Enum.RuStoreError} _code
function rustore_pretend_fail_next(_code)
{
    var _p = __rustore_state().pretend;
    if (!is_undefined(_p)) _p.fail_next = _code;
}

/// @desc A push message arrives.
/// @param {String} _title
/// @param {String} _body
/// @param {Struct} _data
function rustore_pretend_push_message(_title, _body, _data = {})
{
    if (__rustore_pretends()) __rustore_push_event(json_stringify({ kind: "message", message_id: "pretend", title: _title, body: _body, data: _data, shown: _title != "" }));
}

/// @desc Is a pretend window open? "" = no, "purchase", "review" or "update"
/// @returns {String}
function rustore_pretend_get_window()
{
    var _p = __rustore_state().pretend;
    return (is_undefined(_p) || is_undefined(_p.window)) ? "" : _p.window.kind;
}

/// @desc Answers the open window as the player would, for automatic tests. False when no window is open.
/// @param {Enum.RuStorePretendAnswer} _answer
/// @returns {Bool}
function rustore_pretend_answer(_answer)
{
    var _p = __rustore_state().pretend;
    if (is_undefined(_p) || is_undefined(_p.window)) return false;
    var _w = _p.window;
    _p.window = undefined;
    switch (_w.kind)
    {
        case "purchase": __rustore_pretend_paid(_p, _w, _answer); break;
        case "review": // RuStore never tells what the player did
            if (_answer == RuStorePretendAnswer.Fail) __rustore_later(_w.answer, RuStoreError.Network, "", "Pretend store: the window failed", "");
            else __rustore_later(_w.answer, RuStoreError.None, "", "", "");
            break;
        case "update":
            if (_answer == RuStorePretendAnswer.Yes) __rustore_pretend_download(_p, _w.answer);
            else if (_answer == RuStorePretendAnswer.No) __rustore_later(_w.answer, RuStoreError.Cancelled, "0", "The player did not start the update", "");
            else __rustore_later(_w.answer, RuStoreError.InstallFailed, "4002", "Pretend store: the download failed", "");
            break;
    }
    return true;
}

// ------------------------------------------------------------------------------------- what the requests do (private)

/// @ignore True when the request must fail: then it is answered
function __rustore_pretend_fails(_answer, _needs_store = false)
{
    var _p = __rustore_state().pretend;
    var _code = _p.fail_next;
    _p.fail_next = RuStoreError.None;
    if (_code == RuStoreError.None && _needs_store && !_p.store_installed) _code = RuStoreError.StoreNotInstalled;
    if (_code == RuStoreError.None) return false;
    __rustore_later(_answer, _code, "pretend", $"Pretend store: {rustore_error_name(_code)}", "", 5);
    return true;
}

/// @ignore
function __rustore_pretend_ok(_answer, _data = undefined) { __rustore_later(_answer, RuStoreError.None, "", "", is_undefined(_data) ? "" : json_stringify(_data), 5); }

/// @ignore
function __rustore_pretend_simple(_answer, _json = "") { if (!__rustore_pretend_fails(_answer)) __rustore_later(_answer, RuStoreError.None, "", "", _json, 5); }

/// @ignore
function __rustore_pretend_pay_user(_answer) { if (!__rustore_pretend_fails(_answer)) __rustore_pretend_ok(_answer, { logged_in: __rustore_state().pretend.logged_in }); }

/// @ignore
function __rustore_pretend_product(_id)
{
    var _list = __rustore_state().pretend.products;
    for (var _i = 0; _i < array_length(_list); _i++) if (_list[_i].product_id == _id) return _list[_i];
    return undefined;
}

/// @ignore 9900 -> "99 RUB", 9950 -> "99.50 RUB"
function __rustore_pretend_price(_kopecks)
{
    var _rest = _kopecks mod 100;
    return string(_kopecks div 100) + ((_rest > 0) ? ((_rest < 10) ? ".0" : ".") + string(_rest) : "") + " RUB";
}

/// @ignore
function __rustore_pretend_pay_products(_ids, _answer)
{
    if (__rustore_pretend_fails(_answer)) return;
    var _out = [];
    for (var _i = 0; _i < array_length(_ids); _i++)
    {
        var _q = __rustore_pretend_product(_ids[_i]);
        if (is_undefined(_q)) continue; // RuStore leaves out what it doesn't know, too
        var _o = { product_id: _q.product_id, type: __rustore_product_types()[_q.type], title: _q.title, description: _q[$ "description"] ?? "", price: _q.price,
            price_text: __rustore_pretend_price(_q.price), currency: "RUB" };
        if (_q.type == RuStoreProductType.Subscription) _o.periods = [{ kind: "main", duration: "P1M", price: _q.price, currency: "RUB" }];
        array_push(_out, _o);
    }
    __rustore_pretend_ok(_answer, { products: _out });
}

/// @ignore
function __rustore_pretend_find(_purchase_id)
{
    var _list = __rustore_state().pretend.purchases;
    for (var _i = 0; _i < array_length(_list); _i++) if (_list[_i].purchase_id == _purchase_id) return _list[_i];
    return undefined;
}

/// @ignore
function __rustore_pretend_pay_purchase(_o, _answer)
{
    if (__rustore_pretend_fails(_answer)) return;
    var _p = __rustore_state().pretend;
    var _q = __rustore_pretend_product(_o.product_id);
    if (is_undefined(_q)) { __rustore_later(_answer, RuStoreError.ProductNotFound, "4000014", "Product not found", "", 5); return; }
    if (_q.type != RuStoreProductType.Consumable)
    {
        if (_o.quantity > 1) { __rustore_later(_answer, RuStoreError.InvalidArgument, "4000017", "Only consumable products can be bought more than once", "", 5); return; }
        for (var _i = 0; _i < array_length(_p.purchases); _i++)
        {
            var _old = _p.purchases[_i];
            if (_old.product_id == _o.product_id && (_old.status == "CONFIRMED" || _old.status == "PAID" || _old.status == "ACTIVE"))
            {
                __rustore_later(_answer, RuStoreError.AlreadyOwned, (_q.type == RuStoreProductType.Subscription) ? "4000041" : "4000020", "The player has it already", "", 5);
                return;
            }
        }
    }
    var _two = _o.purchase_type != RuStorePurchaseType.OneStep && _q.type != RuStoreProductType.Subscription; // subscriptions have one step only
    var _n = string(_p.next_id);
    _p.next_id += 1;
    var _b = { purchase_id: "pretend-purchase-" + _n, invoice_id: "pretend-invoice-" + _n, order_id: (_o.order_id != "") ? _o.order_id : "pretend-order-" + _n,
        product_id: _q.product_id, type: __rustore_product_types()[_q.type], purchase_type: _two ? "TWO_STEP" : "ONE_STEP", quantity: _o.quantity, sandbox: true,
        status: "INVOICE_CREATED", price: _q.price * _o.quantity, price_text: __rustore_pretend_price(_q.price * _o.quantity), currency: "RUB", description: _q.title,
        time: floor((date_current_datetime() - 25569) * 86400), developer_payload: _o.developer_payload, acknowledgement: "PENDING" };
    array_push(_p.purchases, _b);
    _p.window = { kind: "purchase", answer: _answer, purchase: _b };
    __rustore_pretend_step("created", _b);
}

/// @ignore
function __rustore_pretend_step(_step, _b) { __rustore_pay_step(json_stringify({ step: _step, purchase_id: _b.purchase_id, invoice_id: _b.invoice_id })); }

/// @ignore
function __rustore_pretend_paid(_p, _w, _answer)
{
    var _b = _w.purchase;
    if (_answer == RuStorePretendAnswer.No)
    {
        _b.status = "CANCELLED";
        __rustore_pretend_step("cancelled", _b);
        __rustore_later(_w.answer, RuStoreError.Cancelled, "ProductPurchaseCancelled", "The player closed the payment window", json_stringify(_b));
        return;
    }
    _p.logged_in = true; // the real window asks for the login itself
    __rustore_pretend_step("payment_started", _b);
    if (_answer == RuStorePretendAnswer.Fail)
    {
        _b.status = "REJECTED";
        __rustore_pretend_step("payment_failed", _b);
        __rustore_later(_w.answer, RuStoreError.PaymentFailed, "4040003", "Pretend store: the bank said no", json_stringify(_b));
        return;
    }
    _b.status = (_b.type == "SUBSCRIPTION") ? "ACTIVE" : ((_b.purchase_type == "TWO_STEP") ? "PAID" : "CONFIRMED");
    if (_b.type == "SUBSCRIPTION") _b.expiration_time = _b.time + 30 * 86400;
    __rustore_pretend_step("payment_completed", _b);
    __rustore_later(_w.answer, RuStoreError.None, "", "", json_stringify(_b));
}

/// @ignore Without a status filter: paid products and running subscriptions, as RuStore does
function __rustore_pretend_pay_purchases(_type, _status, _ack, _answer)
{
    if (__rustore_pretend_fails(_answer)) return;
    var _all = __rustore_state().pretend.purchases;
    var _out = [];
    for (var _i = 0; _i < array_length(_all); _i++)
    {
        var _b = _all[_i];
        if (_type != "" && _b.type != _type) continue;
        if (_ack != "" && _b.acknowledgement != _ack) continue;
        if (_status != "" ? (_b.status != _status) : !array_contains(["PAID", "CONFIRMED", "ACTIVE", "PAUSED"], _b.status)) continue;
        array_push(_out, _b);
    }
    __rustore_pretend_ok(_answer, { purchases: _out });
}

/// @ignore The purchase, or undefined after answering that it doesn't exist
function __rustore_pretend_need(_purchase_id, _answer)
{
    var _b = __rustore_pretend_find(_purchase_id);
    if (is_undefined(_b)) __rustore_later(_answer, RuStoreError.PurchaseNotFound, "4000022", "Purchase not found", "", 5);
    return _b;
}

/// @ignore
function __rustore_pretend_pay_purchase_info(_purchase_id, _answer)
{
    if (__rustore_pretend_fails(_answer)) return;
    var _b = __rustore_pretend_need(_purchase_id, _answer);
    if (!is_undefined(_b)) __rustore_pretend_ok(_answer, _b);
}

/// @ignore
function __rustore_pretend_pay_finish(_purchase_id, _take, _payload, _answer)
{
    if (__rustore_pretend_fails(_answer)) return;
    var _b = __rustore_pretend_need(_purchase_id, _answer);
    if (is_undefined(_b)) return;
    if (_b.purchase_type != "TWO_STEP" || _b.status != "PAID")
    {
        var _number = (_b.purchase_type != "TWO_STEP") ? (_take ? "4000026" : "4000028") : (_take ? "4000027" : "4000029");
        __rustore_later(_answer, RuStoreError.WrongState, _number, $"This purchase can't do that: {_b.purchase_type}, {_b.status}", "", 5);
        return;
    }
    _b.status = _take ? "CONFIRMED" : "REVERSED";
    if (_payload != "") _b.developer_payload = _payload;
    __rustore_pretend_ok(_answer);
}

/// @ignore
function __rustore_pretend_pay_acknowledge(_purchase_id, _done, _payload, _answer)
{
    if (__rustore_pretend_fails(_answer)) return;
    var _b = __rustore_pretend_need(_purchase_id, _answer);
    if (is_undefined(_b)) return;
    _b.acknowledgement = _done ? "ACKNOWLEDGED" : "PENDING";
    if (_payload != "") _b.developer_payload = _payload;
    __rustore_pretend_ok(_answer, { acknowledgement: _b.acknowledgement });
}

/// @ignore
function __rustore_pretend_review(_show, _answer)
{
    if (__rustore_pretend_fails(_answer, true)) return;
    var _p = __rustore_state().pretend;
    if (!_p.logged_in) { __rustore_later(_answer, RuStoreError.NotLoggedIn, "RuStoreUserUnauthorizedException", "Pretend store: the player is not signed in", "", 5); return; }
    if (_show) _p.window = { kind: "review", answer: _answer };
    else __rustore_pretend_ok(_answer);
}

/// @ignore
function __rustore_pretend_update_check(_answer)
{
    if (__rustore_pretend_fails(_answer, true)) return;
    var _p = __rustore_state().pretend;
    if (!is_struct(_p.update)) { __rustore_pretend_ok(_answer, { availability: RuStoreUpdateAvailability.NotAvailable }); return; }
    __rustore_pretend_ok(_answer, { availability: (_p.update_status == RuStoreUpdateStatus.Downloading) ? RuStoreUpdateAvailability.InProgress : RuStoreUpdateAvailability.Available,
        status: _p.update_status, version_name: _p.update[$ "version_name"] ?? "", version_code: _p.update[$ "version_code"] ?? 0, file_size: _p.update[$ "file_size"] ?? 0,
        whats_new: _p.update[$ "whats_new"] ?? "", immediate_allowed: true, silent_allowed: true });
}

/// @ignore
function __rustore_pretend_update_start(_type, _answer)
{
    if (__rustore_pretend_fails(_answer, true)) return;
    var _p = __rustore_state().pretend;
    if (!is_struct(_p.update)) { __rustore_later(_answer, RuStoreError.NotReady, "", "RuStore has no update for this game now", "", 5); return; }
    if (_type == RuStoreUpdateType.Silent) __rustore_pretend_download(_p, _answer); // no window
    else _p.window = { kind: "update", answer: _answer };
}

/// @ignore
function __rustore_pretend_download(_p, _answer)
{
    __rustore_later(_answer, RuStoreError.None, "", "", "");
    _p.update_status = RuStoreUpdateStatus.Downloading;
    _p.update_bytes = 0;
    __rustore_pretend_download_step(_p);
}

/// @ignore Ten steps, 6 frames each
function __rustore_pretend_download_step(_p)
{
    if (__rustore_state().pretend != _p || _p.update_status != RuStoreUpdateStatus.Downloading || !is_struct(_p.update)) return;
    var _total = _p.update[$ "file_size"] ?? 0;
    var _end = _p.update_bytes >= _total;
    if (_end) _p.update_status = RuStoreUpdateStatus.Downloaded;
    __rustore_update_event(json_stringify({ status: _p.update_status, bytes: _p.update_bytes, total_bytes: _total }));
    if (_end) return;
    _p.update_bytes = min(_total, _p.update_bytes + ceil(_total / 10));
    call_later(6, time_source_units_frames, method({ p: _p }, function() { __rustore_pretend_download_step(p); }));
}

/// @ignore
function __rustore_pretend_update_install(_answer)
{
    if (__rustore_pretend_fails(_answer, true)) return;
    var _p = __rustore_state().pretend;
    if (_p.update_status != RuStoreUpdateStatus.Downloaded) { __rustore_later(_answer, RuStoreError.InstallFailed, "4011", "Nothing is downloaded", "", 5); return; }
    _p.update_status = RuStoreUpdateStatus.Unknown;
    _p.update = undefined;
    show_debug_message("GMRuStore pretend store: a real update would close the game now");
    __rustore_pretend_ok(_answer);
}

/// @ignore
function __rustore_pretend_config_start(_answer)
{
    if (__rustore_pretend_fails(_answer)) return;
    var _p = __rustore_state().pretend;
    if (_p.config_started) { __rustore_later(_answer, RuStoreError.NotReady, "", "Remote config runs already: its options can't change until the game starts again", "", 5); return; }
    _p.config_started = true;
    __rustore_pretend_ok(_answer);
}

/// @ignore
function __rustore_pretend_config_fetch(_keys, _answer)
{
    if (__rustore_pretend_fails(_answer)) return;
    var _p = __rustore_state().pretend;
    if (!_p.config_started) { __rustore_later(_answer, RuStoreError.NotReady, "", "Call rustore_config_start first", "", 5); return; }
    var _out = [];
    for (var _i = 0; _i < array_length(_keys); _i++) if (struct_exists(_p.config, _keys[_i])) array_push(_out, [_keys[_i], string(_p.config[$ _keys[_i]])]);
    __rustore_pretend_ok(_answer, { values: _out });
}

/// @ignore
function __rustore_pretend_referrer(_answer)
{
    if (__rustore_pretend_fails(_answer, true)) return;
    var _text = __rustore_state().pretend.referrer;
    var _now = floor((date_current_datetime() - 25569) * 86400);
    if (_text == "") __rustore_pretend_ok(_answer, { found: false });
    else __rustore_pretend_ok(_answer, { found: true, referrer: _text, click_time: _now - 60, install_time: _now - 30, click_time_server: _now - 60, install_time_server: _now - 30, from_rustore: true });
}

/// @ignore
function __rustore_pretend_push(_answer, _json = "") { if (!__rustore_pretend_fails(_answer, true)) __rustore_later(_answer, RuStoreError.None, "", "", _json, 5); }

// ------------------------------------------------------------------------------------------------------- the pictures

/// @desc Draws the pretend windows and the red mark, and reads their buttons. Call it last in a Draw GUI event.
function rustore_pretend_draw()
{
    var _p = __rustore_state().pretend;
    if (is_undefined(_p)) return;
    var _ha = draw_get_halign();
    var _va = draw_get_valign();
    var _col = draw_get_colour();
    var _al = draw_get_alpha();
    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _u = min(_gw, _gh * 1.3) / 100;
    draw_set_alpha(1);
    draw_set_valign(fa_top);
    if (!is_undefined(_p.window))
    {
        var _w = _u * 66;
        var _h = _u * 44;
        var _x = (_gw - _w) / 2;
        var _y = (_gh - _h) / 2;
        draw_set_alpha(0.6);
        draw_set_colour(c_black);
        draw_rectangle(0, 0, _gw, _gh, false);
        draw_set_alpha(1);
        draw_set_colour(c_white);
        draw_roundrect_ext(_x, _y, _x + _w, _y + _h, _u * 3, _u * 3, false);
        draw_set_colour(make_colour_rgb(190, 30, 30));
        draw_roundrect_ext(_x, _y, _x + _w, _y + _u * 9, _u * 3, _u * 3, false);
        draw_rectangle(_x, _y + _u * 4, _x + _w, _y + _u * 9, false);
        __rustore_pretend_text(_gw / 2, _y + _u * 2.6, "PRETEND STORE: NOTHING IS BOUGHT", _u * 3.8, c_white, _w - _u * 6);
        var _title = "Rate this game";
        var _line = "The real window belongs to RuStore.";
        var _yes = "Send 5 stars";
        var _no = "Not now";
        var _fail = "";
        if (_p.window.kind == "purchase")
        {
            var _b = _p.window.purchase;
            _title = _b.description + ((_b.quantity > 1) ? $" x {_b.quantity}" : "");
            _line = _b.price_text + ((_b.type == "SUBSCRIPTION") ? " every month" : ((_b.purchase_type == "TWO_STEP") ? ", held until the game confirms" : ""));
            _yes = "Pay";
            _no = "Close";
            _fail = "Bank says no";
        }
        else if (_p.window.kind == "update")
        {
            _title = "Version " + string(_p.update[$ "version_name"] ?? "");
            _line = string(_p.update[$ "whats_new"] ?? "");
            _yes = "Update";
            _no = "Later";
        }
        __rustore_pretend_text(_gw / 2, _y + _u * 13, _title, _u * 5.4, make_colour_rgb(30, 35, 45), _w - _u * 6);
        __rustore_pretend_text(_gw / 2, _y + _u * 21, _line, _u * 3.8, make_colour_rgb(90, 100, 115), _w - _u * 6);
        var _by = _y + _u * 30;
        var _n = (_fail != "") ? 3 : 2;
        var _bw = (_w - _u * 3 * (_n + 1)) / _n;
        var _pick = -1;
        if (__rustore_pretend_button(_x + _u * 3, _by, _bw, _u * 10, _no, false)) _pick = RuStorePretendAnswer.No;
        if (_n == 3 && __rustore_pretend_button(_x + _u * 6 + _bw, _by, _bw, _u * 10, _fail, false)) _pick = RuStorePretendAnswer.Fail;
        if (__rustore_pretend_button(_x + _w - _u * 3 - _bw, _by, _bw, _u * 10, _yes, true)) _pick = RuStorePretendAnswer.Yes;
        if (_pick >= 0) rustore_pretend_answer(_pick);
    }
    else
    {
        draw_set_colour(make_colour_rgb(190, 30, 30));
        draw_rectangle(_gw / 2 - _u * 15, _gh - _u * 3.4, _gw / 2 + _u * 15, _gh, false);
        __rustore_pretend_text(_gw / 2, _gh - _u * 3, "PRETEND STORE", _u * 2.6, c_white, _u * 28);
    }
    draw_set_halign(_ha);
    draw_set_valign(_va);
    draw_set_colour(_col);
    draw_set_alpha(_al);
}

/// @ignore
function __rustore_pretend_text(_x, _y, _text, _size, _colour, _max)
{
    draw_set_halign(fa_center);
    draw_set_colour(_colour);
    var _s = min(_size / max(1, string_height("A")), _max / max(1, string_width(_text)));
    draw_text_transformed(_x, _y, _text, _s, _s, 0);
}

/// @ignore
function __rustore_pretend_button(_x, _y, _w, _h, _label, _strong)
{
    draw_set_colour(_strong ? make_colour_rgb(26, 95, 210) : make_colour_rgb(228, 232, 240));
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, _h * 0.4, _h * 0.4, false);
    draw_set_valign(fa_middle); // a long label is drawn smaller
    __rustore_pretend_text(_x + _w / 2, _y + _h / 2, _label, _h * 0.42, _strong ? c_white : make_colour_rgb(30, 35, 45), _w * 0.88);
    draw_set_valign(fa_top);
    return mouse_check_button_pressed(mb_left) && point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _x, _y, _x + _w, _y + _h);
}
