// The self-test: every check of GMRuStore that a program can do. new RuStoreTests() runs the checks that need no waiting,
// then step() once per frame until it returns true. list holds { name, pass, detail }, info holds lines of text.
// The kinds, marked in each name:
//   [args]    wrong arguments: the same on every platform
//   [none]    platforms without RuStore, and builds where the pretend store is not allowed
//   [real]    RuStore's real SDKs (Android). What they answer depends on the phone and the account, so these checks want
//             one answer per request, with a known code; the info lines say what the answer was. Nothing is bought.
//   [pretend] the whole flow in the pretend store (every platform)

function RuStoreTests() constructor
{
    list = [];
    info = [];
    steps = [];       // the checks that wait: { name, run, after }
    index = -1;
    started = 0;
    ending = -1;
    waiting = false;
    in_request = false;
    calls = {};       // callback name -> how many times it was called
    last = undefined; // the result that arrived
    seen = {};        // what one check leaves for a later one
    events = [];      // steps of purchases, progress of updates, push messages

    static check = function(_name, _pass, _detail = "")
    {
        array_push(list, { name: _name, pass: bool(_pass), detail: string(_detail) });
        return _pass;
    };
    static equal = function(_name, _got, _want)
    {
        var _a = string(_got);
        var _b = string(_want);
        return check(_name, _a == _b, (_a == _b) ? string_copy(_a, 1, 70) : $"got {string_copy(_a, 1, 200)}, want {string_copy(_b, 1, 200)}");
    };
    static note = function(_text) { array_push(info, _text); };
    static failed = function()
    {
        var _n = 0;
        for (var _i = 0; _i < array_length(list); _i++) if (!list[_i].pass) _n += 1;
        return _n;
    };

    /// A callback that counts its calls and finishes the step
    static callback = function(_name)
    {
        calls[$ _name] = 0;
        var _t = self; // inside { } self is the new struct
        return method({ t: _t, n: _name }, function(_result)
        {
            t.calls[$ n] = t.calls[$ n] + 1; // not ++: it breaks on HTML5
            if (t.in_request) t.check($"{n}: not inside the call itself", false);
            t.last = _result;
            t.waiting = false;
        });
    };
    /// A check that waits: _run(callback) asks, _after(result, name) looks at the answer. Both run as methods of the tests.
    static add = function(_name, _run, _after) { array_push(steps, { name: _name, run: method(self, _run), after: method(self, _after) }); };
    /// The same, when only the code of the answer matters
    static expect = function(_name, _code, _run)
    {
        var _t = self;
        array_push(steps, { name: _name, run: method(self, _run), after: method({ t: _t, c: _code }, function(_r, _n)
        {
            t.check(_n, _r.code == c && _r.success == (c == RuStoreError.None), $"{_r.code_name} {_r.sdk_code} {_r.message}");
        }) });
    };
    /// Answers the pretend window shortly after it opens
    static press = function(_answer, _kind)
    {
        var _t = self;
        call_later(12, time_source_units_frames, method({ t: _t, a: _answer, k: _kind }, function()
        {
            t.equal($"[pretend] the {k} window is open", rustore_pretend_get_window(), k);
            rustore_pretend_answer(a);
        }));
    };

    static step = function()
    {
        if (ending >= 0) // late second answers would show up now
        {
            ending -= 1;
            if (ending >= 0) return false;
            var _names = struct_get_names(calls);
            var _bad = "";
            for (var _i = 0; _i < array_length(_names); _i++) if (calls[$ _names[_i]] != 1) _bad += $"{_names[_i]}: {calls[$ _names[_i]]} times. ";
            check($"each of the {array_length(_names)} callbacks was called exactly once", _bad == "", _bad);
            return true;
        }
        if (waiting)
        {
            if (get_timer() - started < 60 * 1000000) return false;
            check(steps[index].name + ": an answer within 60 seconds", false);
            waiting = false;
            last = undefined;
        }
        if (index >= 0 && !is_undefined(last)) steps[index].after(last, steps[index].name);
        last = undefined;
        index += 1;
        if (index >= array_length(steps)) { ending = 60; return false; }
        waiting = true;
        started = get_timer();
        in_request = true;
        steps[index].run(callback($"{index} {steps[index].name}"));
        in_request = false;
        return false;
    };

    // ------------------------------------------------------------------------------------------------- [args], [none]

    static throws = function(_name, _f)
    {
        var _text = "";
        try { _f(); }
        catch (_e) { _text = is_string(_e) ? _e : string(_e[$ "message"]); }
        check("[args] " + _name + " is refused at once", _text != "", _text);
    };
    static values = function()
    {
        equal("[args] version", rustore_get_version(), "1.0.0");
        throws("a callback that is no function", function() { rustore_pay_check("x"); });
        throws("a step callback that is no function", function() { rustore_pay_set_step_callback("x"); });
        throws("an update callback that is no function", function() { rustore_update_set_callback("x"); });
        throws("a push callback that is no function", function() { rustore_push_set_callback("x"); });
        check("[args] parts that don't exist", !rustore_is_part_included(-1) && !rustore_is_part_included(6) && !rustore_is_part_included("payments"));
        var _ok = true;
        for (var _i = -8; _i <= 19; _i++) if (_i != -1 && _i != -8 && rustore_error_name(_i) == "Unknown") _ok = false;
        check("[args] every error has a name", _ok && rustore_error_name(-100) == "SdkError" && rustore_error_name(999) == "Unknown");
        equal("[args] a config value that isn't there", rustore_config_get("nothing", "mine"), "mine");
        equal("[args] a config number that isn't there", rustore_config_get_real("nothing", 7), "7");
        rustore_pay_check(undefined); // no callback: nothing happens
    };

    static bad = function(_name, _run) { expect("[args] " + _name, RuStoreError.InvalidArgument, _run); };
    static wrong_arguments = function()
    {
        bad("products: not an array", function(_cb) { rustore_pay_get_products("coins", _cb); });
        bad("products: an empty array", function(_cb) { rustore_pay_get_products([], _cb); });
        bad("products: more than 1000", function(_cb) { rustore_pay_get_products(array_create(1001, "a"), _cb); });
        bad("products: a number inside", function(_cb) { rustore_pay_get_products(["a", 5], _cb); });
        bad("purchase: no product", function(_cb) { rustore_pay_purchase("", _cb); });
        bad("purchase: options that are no struct", function(_cb) { rustore_pay_purchase("a", _cb, 5); });
        bad("purchase: an unknown option", function(_cb) { rustore_pay_purchase("a", _cb, { qantity: 1 }); });
        bad("purchase: half a product", function(_cb) { rustore_pay_purchase("a", _cb, { quantity: 1.5 }); });
        bad("purchase: none of a product", function(_cb) { rustore_pay_purchase("a", _cb, { quantity: 0 }); });
        bad("purchase: a type that doesn't exist", function(_cb) { rustore_pay_purchase("a", _cb, { purchase_type: 9 }); });
        bad("purchase: an order id that is too long", function(_cb) { rustore_pay_purchase("a", _cb, { order_id: string_repeat("x", 151) }); });
        bad("purchase: a payload that is too long", function(_cb) { rustore_pay_purchase("a", _cb, { developer_payload: string_repeat("x", 251) }); });
        bad("purchase: a user id that is too long", function(_cb) { rustore_pay_purchase("a", _cb, { app_user_id: string_repeat("x", 129) }); });
        bad("purchases: an unknown filter", function(_cb) { rustore_pay_get_purchases(_cb, { product: 1 }); });
        bad("purchases: a status RuStore can't filter by", function(_cb) { rustore_pay_get_purchases(_cb, { status: RuStorePurchaseStatus.Refunded }); });
        bad("purchases: a type that doesn't exist", function(_cb) { rustore_pay_get_purchases(_cb, { type: 4 }); });
        bad("one purchase: no id", function(_cb) { rustore_pay_get_purchase("", _cb); });
        bad("confirm: a number as id", function(_cb) { rustore_pay_confirm(12, _cb); });
        bad("cancel: no id", function(_cb) { rustore_pay_cancel("", _cb); });
        bad("acknowledge: a text as done", function(_cb) { rustore_pay_acknowledge("a", _cb, "yes"); });
        bad("update: a type that doesn't exist", function(_cb) { rustore_update_start(3, _cb); });
        bad("install: a text as type", function(_cb) { rustore_update_install("flexible", _cb); });
        bad("config: no app id", function(_cb) { rustore_config_start("", _cb); });
        bad("config: an unknown option", function(_cb) { rustore_config_start("a", _cb, { user: "b" }); });
        bad("config: an environment that doesn't exist", function(_cb) { rustore_config_start("a", _cb, { environment: "test" }); });
        bad("config: no keys", function(_cb) { rustore_config_fetch([], _cb); });
        bad("push: no topic", function(_cb) { rustore_push_subscribe("", _cb); });
    };

    /// Every request once, with good arguments that buy nothing: [name, part, function]
    static requests = function()
    {
        return [
            ["pay_check", RuStorePart.Payments, function(_cb) { rustore_pay_check(_cb); }],
            ["pay_is_user_logged_in", RuStorePart.Payments, function(_cb) { rustore_pay_is_user_logged_in(_cb); }],
            ["pay_get_products", RuStorePart.Payments, function(_cb) { rustore_pay_get_products(["gmrustore_test"], _cb); }],
            ["pay_get_purchases", RuStorePart.Payments, function(_cb) { rustore_pay_get_purchases(_cb); }],
            ["pay_get_purchases with filters", RuStorePart.Payments, function(_cb) { rustore_pay_get_purchases(_cb, { type: RuStoreProductType.Subscription, status: RuStorePurchaseStatus.Active, acknowledgement: RuStoreAcknowledgement.Pending }); }],
            ["pay_get_purchase", RuStorePart.Payments, function(_cb) { rustore_pay_get_purchase("gmrustore-test", _cb); }],
            ["pay_confirm", RuStorePart.Payments, function(_cb) { rustore_pay_confirm("gmrustore-test", _cb, "note"); }],
            ["pay_cancel", RuStorePart.Payments, function(_cb) { rustore_pay_cancel("gmrustore-test", _cb); }],
            ["pay_acknowledge", RuStorePart.Payments, function(_cb) { rustore_pay_acknowledge("gmrustore-test", _cb); }],
            ["pay_get_old_subscriptions", RuStorePart.Payments, function(_cb) { rustore_pay_get_old_subscriptions(_cb); }],
            ["review_prepare", RuStorePart.Reviews, function(_cb) { rustore_review_prepare(_cb); }],
            ["review_show", RuStorePart.Reviews, function(_cb) { rustore_review_show(_cb); }],
            ["update_check", RuStorePart.Updates, function(_cb) { rustore_update_check(_cb); }],
            ["update_start", RuStorePart.Updates, function(_cb) { rustore_update_start(RuStoreUpdateType.Silent, _cb); }],
            ["update_install", RuStorePart.Updates, function(_cb) { rustore_update_install(RuStoreUpdateType.Flexible, _cb); }],
            ["config_fetch before the start", RuStorePart.RemoteConfig, function(_cb) { rustore_config_fetch(["a"], _cb); }],
            ["config_start", RuStorePart.RemoteConfig, function(_cb) { rustore_config_start("gmrustore-test", _cb, { account: "a", language: "en", device_id: "d", device_model: "m", os_version: "1", app_version: "1", app_build: "1", environment: "beta" }); }],
            ["config_fetch", RuStorePart.RemoteConfig, function(_cb) { rustore_config_fetch(["a", "b"], _cb); }],
            ["referrer_get", RuStorePart.InstallReferrer, function(_cb) { rustore_referrer_get(_cb); }],
            ["push_check", RuStorePart.Push, function(_cb) { rustore_push_check(_cb); }],
            ["push_get_token", RuStorePart.Push, function(_cb) { rustore_push_get_token(_cb); }],
            ["push_subscribe", RuStorePart.Push, function(_cb) { rustore_push_subscribe("news", _cb); }],
            ["push_unsubscribe", RuStorePart.Push, function(_cb) { rustore_push_unsubscribe("news", _cb); }],
            ["push_delete_token", RuStorePart.Push, function(_cb) { rustore_push_delete_token(_cb); }]
        ];
    };
    static unsupported = function()
    {
        check("[none] values without RuStore", !rustore_is_supported() && !rustore_is_store_installed() && rustore_get_installer() == "" && !rustore_is_part_included(RuStorePart.Payments));
        var _all = requests();
        for (var _i = 0; _i < array_length(_all); _i++) expect("[none] " + _all[_i][0] + ": NotSupported", RuStoreError.NotSupported, _all[_i][2]);
        add("[none] the fields are there after an error", function(_cb) { rustore_pay_purchase("a", _cb); }, function(_r, _n)
        {
            check(_n, !_r.success && _r.purchase_id == "" && _r.product_id == "" && _r.quantity == 1 && !_r.sandbox && !_r.pretend && _r.code_name == "NotSupported");
        });
    };
    static real_sdk = function()
    {
        var _parts = "";
        for (var _i = 0; _i <= RuStorePart.Push; _i++) _parts += $"{__rustore_part_names()[_i]} {rustore_is_part_included(_i) ? "on" : "off"}, ";
        note($"parts: {_parts}RuStore app: {rustore_is_store_installed() ? "installed" : "not installed"}, installed by '{rustore_get_installer()}'");
        rustore_update_set_callback(function(_e) { });
        rustore_push_set_callback(function(_e) { });
        var _all = requests();
        for (var _i = 0; _i < array_length(_all); _i++)
        {
            var _t = self;
            array_push(steps, { name: "[real] " + _all[_i][0], run: _all[_i][2], after: method({ t: _t, part: _all[_i][1] }, function(_r, _n)
            {
                t.note($"{_n}: {_r.code_name} '{_r.sdk_code}' {string_copy(_r.message, 1, 160)}");
                var _included = rustore_is_part_included(part);
                t.check(_n + (_included ? ": one answer" : ": NotIncluded"), _r.code_name != "Unknown" && !_r.pretend && _r.success == (_r.code == 0) && (_r.code == RuStoreError.NotIncluded) == !_included, _r.code_name);
                // errors of the extension itself (a class or function it looks for is gone), not of RuStore
                t.check(_n + ": no broken link to the SDK", string_pos("NoSuch", _r.sdk_code) == 0 && string_pos("ClassNotFound", _r.sdk_code) == 0 && string_pos("NoClassDef", _r.sdk_code) == 0
                    && string_pos("ClassCast", _r.sdk_code) == 0 && string_pos("IllegalAccess", _r.sdk_code) == 0 && string_pos("InvocationTarget", _r.sdk_code) == 0 && string_pos("NullPointer", _r.sdk_code) == 0, _r.sdk_code);
                if (_included && !rustore_is_store_installed() && (part == RuStorePart.Reviews || part == RuStorePart.InstallReferrer))
                    t.equal(_n + ": without the RuStore app", _r.code_name, "StoreNotInstalled");
            }) });
        }
    };

    // ------------------------------------------------------------------------------------------------------ [pretend]

    static pretend_refused = function()
    {
        check("[none] the pretend store refuses to start in this build", !rustore_pretend_start() && !rustore_pretend_is_running());
        rustore_pretend_set("logged_in", false); // without a store these do nothing
        rustore_pretend_fail_next(RuStoreError.Network);
        rustore_pretend_push_message("a", "b");
        rustore_pretend_stop();
        check("[none] no pretend window", rustore_pretend_get_window() == "" && !rustore_pretend_answer(RuStorePretendAnswer.Yes));
    };

    static pretend_store = function()
    {
        add("[pretend] start", function(_cb)
        {
            throws("an unknown option of the pretend store", function() { rustore_pretend_start({ product: [] }); });
            check("[pretend] starts", rustore_pretend_start() && rustore_pretend_is_running() && rustore_is_supported() && rustore_is_store_installed());
            throws("an unknown pretend value", function() { rustore_pretend_set("money", 5); });
            check("[pretend] installer and parts", rustore_get_installer() == "ru.vk.store" && rustore_is_part_included(RuStorePart.Push));
            rustore_open_store();
            rustore_open_store_login();
            rustore_open_store_download_page();
            rustore_pay_set_step_callback(method(self, function(_e) { array_push(events, _e.step_name); seen.step_id = _e.purchase_id; }));
            rustore_update_set_callback(method(self, function(_e) { array_push(events, _e.status); seen.bytes = _e.bytes; seen.total = _e.total_bytes; }));
            rustore_push_set_callback(method(self, function(_e) { seen.push = _e; }));
            rustore_pay_check(_cb);
        }, function(_r, _n) { check(_n, _r.success && _r.pretend && _r.code_name == "None"); });
        add("[pretend] signed in", function(_cb) { rustore_pay_is_user_logged_in(_cb); }, function(_r, _n) { check(_n, _r.success && _r.logged_in); });

        // products
        add("[pretend] products", function(_cb) { rustore_pay_get_products(["coins_100", "vip_month", "not_there"], _cb); }, function(_r, _n)
        {
            if (!equal(_n + ": how many", array_length(_r.products), 2)) return;
            var _p = _r.products[0];
            check(_n + ": a consumable", _p.product_id == "coins_100" && _p.type == RuStoreProductType.Consumable && _p.price == 9900 && _p.price_text == "99 RUB" && _p.currency == "RUB"
                && _p.title == "100 coins" && array_length(_p.periods) == 0 && is_undefined(_p.promotion));
            _p = _r.products[1];
            check(_n + ": a subscription", _p.type == RuStoreProductType.Subscription && array_length(_p.periods) == 1 && _p.periods[0].kind == "main" && _p.periods[0].duration == "P1M" && _p.periods[0].price == 19900);
        });

        // one step
        add("[pretend] buy", function(_cb)
        {
            events = [];
            rustore_pay_purchase("coins_100", _cb, { quantity: 3, order_id: "my-order", developer_payload: "level 4", app_user_id: "u1", app_user_email: "a@example.com", dark_theme: true });
            press(RuStorePretendAnswer.Yes, "purchase");
        }, function(_r, _n)
        {
            check(_n, _r.success && _r.product_id == "coins_100" && _r.quantity == 3 && _r.order_id == "my-order" && _r.sandbox && _r.type == RuStoreProductType.Consumable && _r.purchase_type == RuStorePurchaseType.OneStep
                && _r.purchase_id != "" && _r.invoice_id != "");
            equal(_n + ": the steps", events, ["created", "payment_started", "payment_completed"]);
            equal(_n + ": the id of the steps", seen.step_id, _r.purchase_id);
            seen.first = _r.purchase_id;
        });
        add("[pretend] one purchase", function(_cb) { rustore_pay_get_purchase(seen.first, _cb); }, function(_r, _n)
        {
            var _p = _r.purchase;
            if (!check(_n, _r.success && is_struct(_p))) return;
            check(_n + ": its fields", _p.status == RuStorePurchaseStatus.Confirmed && _p.status_name == "CONFIRMED" && _p.price == 29700 && _p.base_price == 29700 && _p.price_text == "297 RUB"
                && _p.developer_payload == "level 4" && _p.acknowledgement == RuStoreAcknowledgement.Pending && _p.time > 1700000000 && array_length(_p.discounts) == 0 && _p.expiration_time == 0);
        });
        add("[pretend] acknowledge", function(_cb) { rustore_pay_acknowledge(seen.first, _cb, true, "given"); }, function(_r, _n) { check(_n, _r.success && _r.acknowledgement == RuStoreAcknowledgement.Acknowledged); });
        add("[pretend] only purchases that were not given", function(_cb) { rustore_pay_get_purchases(_cb, { acknowledgement: RuStoreAcknowledgement.Pending }); },
            function(_r, _n) { check(_n, _r.success && array_length(_r.purchases) == 0); });
        add("[pretend] only given consumables", function(_cb) { rustore_pay_get_purchases(_cb, { type: RuStoreProductType.Consumable, acknowledgement: RuStoreAcknowledgement.Acknowledged, status: RuStorePurchaseStatus.Confirmed }); },
            function(_r, _n) { check(_n, _r.success && array_length(_r.purchases) == 1 && _r.purchases[0].developer_payload == "given"); });
        expect("[pretend] a one-step purchase can't be confirmed", RuStoreError.WrongState, function(_cb) { rustore_pay_confirm(seen.first, _cb); });
        expect("[pretend] a one-step purchase can't be cancelled", RuStoreError.WrongState, function(_cb) { rustore_pay_cancel(seen.first, _cb); });

        // closed, refused
        add("[pretend] the player closes the window", function(_cb) { events = []; rustore_pay_purchase("coins_100", _cb); press(RuStorePretendAnswer.No, "purchase"); }, function(_r, _n)
        {
            check(_n, _r.code == RuStoreError.Cancelled && !_r.success && _r.purchase_id != "");
            equal(_n + ": the steps", events, ["created", "cancelled"]);
        });
        add("[pretend] the bank says no", function(_cb) { rustore_pay_purchase("coins_100", _cb); press(RuStorePretendAnswer.Fail, "purchase"); }, function(_r, _n)
        {
            check(_n, _r.code == RuStoreError.PaymentFailed && _r.product_id == "coins_100");
            seen.failed = _r.purchase_id;
        });
        add("[pretend] what became of it", function(_cb) { rustore_pay_get_purchase(seen.failed, _cb); }, function(_r, _n) { check(_n, _r.success && _r.purchase.status == RuStorePurchaseStatus.Rejected); });
        expect("[pretend] a product that doesn't exist", RuStoreError.ProductNotFound, function(_cb) { rustore_pay_purchase("not_there", _cb); });
        add("[pretend] a purchase that doesn't exist", function(_cb) { rustore_pay_get_purchase("nothing", _cb); }, function(_r, _n) { check(_n, _r.code == RuStoreError.PurchaseNotFound && is_undefined(_r.purchase)); });

        // two steps
        add("[pretend] buy in two steps", function(_cb) { rustore_pay_purchase("no_ads", _cb, { purchase_type: RuStorePurchaseType.TwoStep }); press(RuStorePretendAnswer.Yes, "purchase"); },
            function(_r, _n) { check(_n, _r.success && _r.purchase_type == RuStorePurchaseType.TwoStep); seen.two = _r.purchase_id; });
        add("[pretend] the money is held", function(_cb) { rustore_pay_get_purchases(_cb, { status: RuStorePurchaseStatus.Paid }); }, function(_r, _n) { check(_n, _r.success && array_length(_r.purchases) == 1 && _r.purchases[0].purchase_id == seen.two); });
        expect("[pretend] give it back", RuStoreError.None, function(_cb) { rustore_pay_cancel(seen.two, _cb); });
        expect("[pretend] not twice", RuStoreError.WrongState, function(_cb) { rustore_pay_cancel(seen.two, _cb); });
        add("[pretend] buy it again", function(_cb) { rustore_pay_purchase("no_ads", _cb, { purchase_type: RuStorePurchaseType.TwoStepOnly }); press(RuStorePretendAnswer.Yes, "purchase"); },
            function(_r, _n) { check(_n, _r.success); seen.two = _r.purchase_id; });
        expect("[pretend] take the money", RuStoreError.None, function(_cb) { rustore_pay_confirm(seen.two, _cb, "done"); });
        expect("[pretend] a thing for ever is bought once", RuStoreError.AlreadyOwned, function(_cb) { rustore_pay_purchase("no_ads", _cb); });
        expect("[pretend] only consumables have a quantity", RuStoreError.InvalidArgument, function(_cb) { rustore_pay_purchase("vip_month", _cb, { quantity: 2 }); });

        // subscription
        add("[pretend] subscribe", function(_cb) { rustore_pay_purchase("vip_month", _cb, { purchase_type: RuStorePurchaseType.TwoStep }); press(RuStorePretendAnswer.Yes, "purchase"); },
            function(_r, _n) { check(_n + " (one step always)", _r.success && _r.purchase_type == RuStorePurchaseType.OneStep && _r.type == RuStoreProductType.Subscription); });
        add("[pretend] the subscription runs", function(_cb) { rustore_pay_get_purchases(_cb, { type: RuStoreProductType.Subscription }); },
            function(_r, _n) { check(_n, array_length(_r.purchases) == 1 && _r.purchases[0].status == RuStorePurchaseStatus.Active && _r.purchases[0].expiration_time > _r.purchases[0].time); });
        add("[pretend] all purchases", function(_cb) { rustore_pay_get_purchases(_cb); }, function(_r, _n) { equal(_n, array_length(_r.purchases), 3); });
        add("[pretend] old subscriptions", function(_cb) { rustore_pay_get_old_subscriptions(_cb); }, function(_r, _n) { check(_n, _r.success && array_length(_r.purchases) == 0); });

        // a double tap
        add("[pretend] a second purchase at the same time", function(_cb)
        {
            calls[$ "the first of two"] = 0; // counted, but it doesn't end this step
            rustore_pay_purchase("coins_100", method(self, function(_r)
            {
                calls[$ "the first of two"] = calls[$ "the first of two"] + 1;
                check("[pretend] the first of two purchases is answered by its own window", _r.code == RuStoreError.Cancelled, _r.code_name);
            }));
            rustore_pay_purchase("coins_100", _cb);
        }, function(_r, _n)
        {
            check(_n, _r.code == RuStoreError.Busy);
            equal(_n + ": the first is still open", rustore_pretend_get_window(), "purchase");
            rustore_pretend_answer(RuStorePretendAnswer.No);
        });

        // reviews
        expect("[pretend] prepare a review", RuStoreError.None, function(_cb) { rustore_review_prepare(_cb); });
        expect("[pretend] review", RuStoreError.None, function(_cb) { rustore_review_show(_cb); press(RuStorePretendAnswer.Yes, "review"); });
        expect("[pretend] a closed review looks the same", RuStoreError.None, function(_cb) { rustore_review_show(_cb); press(RuStorePretendAnswer.No, "review"); });
        expect("[pretend] reviews need a signed in player", RuStoreError.NotLoggedIn, function(_cb) { rustore_pretend_set("logged_in", false); rustore_review_show(_cb); });
        expect("[pretend] reviews need the RuStore app", RuStoreError.StoreNotInstalled, function(_cb) { rustore_pretend_set("store_installed", false); rustore_review_show(_cb); });
        expect("[pretend] payments don't need it", RuStoreError.None, function(_cb) { rustore_pay_check(_cb); });

        // updates
        add("[pretend] an update", function(_cb) { rustore_pretend_set("store_installed", true); rustore_pretend_set("logged_in", true); rustore_update_check(_cb); },
            function(_r, _n) { check(_n, _r.success && _r.available && _r.version_name == "2.0" && _r.version_code == 200 && _r.file_size == 48000000 && _r.immediate_allowed && _r.whats_new != ""); });
        expect("[pretend] nothing to install yet", RuStoreError.InstallFailed, function(_cb) { rustore_update_install(RuStoreUpdateType.Flexible, _cb); });
        expect("[pretend] the player says later", RuStoreError.Cancelled, function(_cb) { rustore_update_start(RuStoreUpdateType.Flexible, _cb); press(RuStorePretendAnswer.No, "update"); });
        expect("[pretend] the download fails", RuStoreError.InstallFailed, function(_cb) { rustore_update_start(RuStoreUpdateType.Flexible, _cb); press(RuStorePretendAnswer.Fail, "update"); });
        expect("[pretend] the update starts", RuStoreError.None, function(_cb) { events = []; rustore_update_start(RuStoreUpdateType.Flexible, _cb); press(RuStorePretendAnswer.Yes, "update"); });
        add("[pretend] it downloads", function(_cb) { seen.cb = _cb; call_later(100, time_source_units_frames, method(self, function() { rustore_update_install(RuStoreUpdateType.Flexible, seen.cb); })); }, function(_r, _n)
        {
            check(_n + " and installs", _r.success, _r.message);
            equal(_n + ": messages", array_length(events), 11);
            check(_n + ": the last message", array_last(events) == RuStoreUpdateStatus.Downloaded && seen.bytes == 48000000 && seen.total == 48000000);
        });
        add("[pretend] then there is none", function(_cb) { rustore_update_check(_cb); }, function(_r, _n) { check(_n, _r.success && !_r.available && _r.availability == RuStoreUpdateAvailability.NotAvailable); });
        expect("[pretend] nothing to start", RuStoreError.NotReady, function(_cb) { rustore_update_start(RuStoreUpdateType.Immediate, _cb); });

        // remote config
        expect("[pretend] config before the start", RuStoreError.NotReady, function(_cb) { rustore_config_fetch(["welcome"], _cb); });
        expect("[pretend] config start", RuStoreError.None, function(_cb) { rustore_config_start("my-app", _cb, { account: "u1", environment: "beta" }); });
        expect("[pretend] config start twice", RuStoreError.NotReady, function(_cb) { rustore_config_start("my-app", _cb); });
        add("[pretend] config", function(_cb) { rustore_pretend_set("config", { welcome: "Hi", on: "true", speed: "2.5", layer: "top", word: "abc" }); rustore_config_fetch(["welcome", "on", "speed", "layer", "word", "missing"], _cb); }, function(_r, _n)
        {
            check(_n, _r.success && _r.count == 5);
            equal(_n + ": texts", rustore_config_get("welcome") + rustore_config_get("layer") + rustore_config_get("missing", "-"), "Hitop-");
            check(_n + ": numbers", rustore_config_get_real("speed") == 2.5 && rustore_config_get_real("on") == 1 && rustore_config_get_real("word", 9) == 9 && rustore_config_get_real("missing", 8) == 8);
            rustore_pretend_fail_next(RuStoreError.Network);
        });
        add("[pretend] config without a network", function(_cb) { rustore_config_fetch(["welcome"], _cb); }, function(_r, _n)
        {
            check(_n, _r.code == RuStoreError.Network && _r.count == 0);
            equal(_n + ": the old values stay", rustore_config_get("welcome"), "Hi");
        });

        // referrer, push
        add("[pretend] no referrer", function(_cb) { rustore_referrer_get(_cb); }, function(_r, _n) { check(_n, _r.success && !_r.found && _r.referrer == ""); });
        add("[pretend] a referrer", function(_cb) { rustore_pretend_set("referrer", "source=friend"); rustore_referrer_get(_cb); }, function(_r, _n) { check(_n, _r.found && _r.referrer == "source=friend" && _r.from_rustore && _r.install_time > _r.click_time); });
        expect("[pretend] push works", RuStoreError.None, function(_cb) { rustore_push_check(_cb); });
        add("[pretend] push token", function(_cb) { rustore_push_get_token(_cb); }, function(_r, _n) { check(_n, _r.success && _r.token != ""); });
        expect("[pretend] push topic", RuStoreError.None, function(_cb) { rustore_push_subscribe("news", _cb); });
        expect("[pretend] push topic ends", RuStoreError.None, function(_cb) { rustore_push_unsubscribe("news", _cb); });
        add("[pretend] a push message", function(_cb) { rustore_pretend_push_message("Title \u00e9 \u044f", "Body", { gift: "5" }); rustore_push_delete_token(_cb); }, function(_r, _n)
        {
            check(_n, _r.success && seen.push.kind == "message" && seen.push.title == "Title \u00e9 \u044f" && seen.push.body == "Body" && seen.push.data[$ "gift"] == "5" && seen.push.shown && seen.push.pretend);
        });

        // every error can be played, and the end closes an open window
        add("[pretend] a blocked player", function(_cb) { rustore_pretend_fail_next(RuStoreError.UserBanned); rustore_pay_purchase("coins_100", _cb); }, function(_r, _n) { check(_n, _r.code == RuStoreError.UserBanned && _r.message != ""); });
        add("[pretend] the store stops with an open window", function(_cb)
        {
            rustore_pay_purchase("coins_100", _cb);
            call_later(10, time_source_units_frames, function() { rustore_pretend_stop(); });
        }, function(_r, _n)
        {
            check(_n, _r.code == RuStoreError.Cancelled && _r.pretend && !rustore_pretend_is_running() && rustore_pretend_get_window() == "");
            rustore_pay_set_step_callback(undefined);
            rustore_update_set_callback(undefined);
            rustore_push_set_callback(undefined);
            check("[pretend] afterwards everything is as before", rustore_is_supported() == __rustore_native() && rustore_config_get("welcome", "gone") == "gone");
        });
    };

    values();
    wrong_arguments();
    if (__rustore_native()) real_sdk(); else unsupported();
    if (rustore_pretend_is_allowed()) pretend_store(); else pretend_refused();
}
