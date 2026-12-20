// GMRuStore_functions: RuStore's Android SDKs for GameMaker. Not made by RuStore and not connected with it.
// Android only. On the other platforms the same functions answer RuStoreError.NotSupported, or play the pretend store
// (script GMRuStore_pretend).
//
// Every request takes a callback(result). It is called exactly once, always in a later frame, also when the request
// fails. result = { success, code, code_name, sdk_code, message, pretend } and the fields of that request. All fields
// are always there, also after an error, with empty values.

#macro RUSTORE_VERSION "1.0.0"

/// Why a request failed. Numbers below 0 come from this extension.
enum RuStoreError
{
    None = 0,
    StoreNotInstalled = 1,   // reviews, updates, push and the referrer need the RuStore app on the phone
    StoreOutdated = 2,       // the RuStore app is too old
    NotLoggedIn = 3,         // the player has not signed in
    UserBanned = 4,
    GameBanned = 5,          // RuStore blocked the game, its company or its payments
    Cancelled = 6,           // the player closed the window
    Network = 7,             // no network, or an error on the server
    StoreUnavailable = 8,    // the RuStore app does not answer, or can't do this
    PaymentFailed = 9,
    Misconfigured = 10,      // app ID, package name, signing key or return link don't match RuStore Console
    RequestLimit = 11,       // reviews: asked too often
    AlreadyReviewed = 12,
    InstallFailed = 13,      // updates: sdk_code has RuStore's number
    AlreadyOwned = 14,
    ProductNotFound = 15,
    PurchaseNotFound = 16,
    UnfinishedPurchase = 17, // the player has an open purchase of this product
    WrongState = 18,         // confirm or cancel: this purchase can't do that now
    Security = 19,
    NotSupported = -2,       // not Android
    InvalidArgument = -3,    // message says which one
    NotIncluded = -4,        // the part is off in the extension's options
    NoActivity = -5,         // the game is closing or not on the screen
    Busy = -6,               // the same request is still running
    NotReady = -7,           // something has to be called first, or there is nothing to do: read message
    SdkError = -100          // anything else: read message
}

/// The parts of the extension: each has its own option
enum RuStorePart { Payments, Reviews, Updates, RemoteConfig, InstallReferrer, Push }

enum RuStoreProductType { Unknown = 0, Consumable = 1, NonConsumable = 2, Subscription = 3 }

/// OneStep: the player pays at once. TwoStep: the money is held until rustore_pay_confirm or rustore_pay_cancel.
/// TwoStep may become OneStep when the player's way of paying can't hold money; TwoStepOnly offers only those that can.
enum RuStorePurchaseType { Unknown = 0, OneStep = 1, TwoStep = 2, TwoStepOnly = 3 }

/// Products use the first block, subscriptions mostly the second
enum RuStorePurchaseStatus
{
    Unknown = 0, Created = 1, Processing = 2, Executing = 3, Paid = 4, Confirmed = 5, Cancelled = 6, Rejected = 7, Expired = 8,
    Reversed = 9, Refunding = 10, Refunded = 11,
    Active = 12, Paused = 13, Terminated = 14, Closed = 15
}

/// Your own note on a purchase: did the player get the goods?
enum RuStoreAcknowledgement { Unknown = 0, Pending = 1, Acknowledged = 2 }

enum RuStorePayStep { Unknown = 0, Created = 1, PaymentStarted = 2, PaymentCompleted = 3, PaymentFailed = 4, Cancelled = 5 }

/// RuStore's own numbers in the next three
enum RuStoreUpdateAvailability { Unknown = 0, NotAvailable = 1, Available = 2, InProgress = 3 }
enum RuStoreUpdateStatus { Unknown = 0, Downloaded = 1, Downloading = 2, Failed = 3, Installing = 4, Pending = 5, Interrupted = 6 }
/// Flexible: downloads while the game runs. Immediate: a screen over the game until it is done. Silent: no window of RuStore.
enum RuStoreUpdateType { Flexible = 0, Immediate = 1, Silent = 2 }

// ------------------------------------------------------------------------------------------------------ private state

/// @ignore
function __rustore_state()
{
    static _s = {
        parts: undefined,        // JSON of the native layer, read once
        busy: {},                // request -> until when a second one is refused (microseconds)
        on_pay: undefined,
        on_update: undefined,
        on_push: undefined,
        update_listens: false,
        push_listens: false,
        config: {},              // "k_" + key -> text
        pretend: undefined       // GMRuStore_pretend
    };
    return _s;
}

/// @ignore
function __rustore_native()
{
    static _native = os_type == os_android && os_browser == browser_not_a_browser && extension_exists("GMRuStore");
    return _native;
}

/// @ignore
function __rustore_pretends() { return !is_undefined(__rustore_state().pretend); }

/// @ignore
function __rustore_result(_code, _sdk_code = "", _message = "")
{
    return { success: _code == RuStoreError.None, code: _code, code_name: rustore_error_name(_code), sdk_code: _sdk_code, message: _message, pretend: __rustore_pretends() };
}

/// @ignore A field of the answer; its default when it is missing
function __rustore_field(_data, _name, _default)
{
    if (!is_struct(_data)) return _default;
    return _data[$ _name] ?? _default;
}

/// @ignore RuStore's word -> number of the enum: _words[number]
function __rustore_word(_words, _word)
{
    for (var _i = 0; _i < array_length(_words); _i++) if (_words[_i] == _word) return _i;
    return 0;
}
/// @ignore
function __rustore_product_types() { static _t = ["", "CONSUMABLE_PRODUCT", "NON_CONSUMABLE_PRODUCT", "SUBSCRIPTION"]; return _t; }
/// @ignore
function __rustore_purchase_types() { static _t = ["UNDEFINED", "ONE_STEP", "TWO_STEP"]; return _t; }
/// @ignore
function __rustore_statuses()
{
    static _t = ["", "INVOICE_CREATED", "PROCESSING", "EXECUTING", "PAID", "CONFIRMED", "CANCELLED", "REJECTED", "EXPIRED", "REVERSED", "REFUNDING", "REFUNDED",
        "ACTIVE", "PAUSED", "TERMINATED", "CLOSED"];
    return _t;
}
/// @ignore
function __rustore_acknowledgements() { static _t = ["UNKNOWN", "PENDING", "ACKNOWLEDGED"]; return _t; }
/// @ignore
function __rustore_steps() { static _t = ["", "created", "payment_started", "payment_completed", "payment_failed", "cancelled"]; return _t; }

/// @ignore
function __rustore_part_names() { static _t = ["payments", "reviews", "updates", "remote_config", "install_referrer", "push"]; return _t; }

/// @ignore Starts a request. Returns the callback for the native layer or the pretend store, or undefined when the
/// request can't run: then the game's callback gets the reason in the next frame.
/// _read(data, result) adds the request's own fields; data is undefined after an error without data.
function __rustore_begin(_name, _callback, _read, _problem = "", _busy_seconds = 0)
{
    if (!is_undefined(_callback) && !is_callable(_callback)) throw ($"{_name}: the callback must be a function");
    var _s = __rustore_state();
    var _code = RuStoreError.None;
    if (_problem != "") _code = RuStoreError.InvalidArgument;
    else if (!rustore_is_supported())
    {
        _code = RuStoreError.NotSupported;
        _problem = "RuStore's SDKs run on Android only";
    }
    else if (_busy_seconds > 0 && get_timer() < (_s.busy[$ _name] ?? 0))
    {
        _code = RuStoreError.Busy;
        _problem = "the last one is still running";
    }
    var _answer = method({ callback: _callback, read: _read, request: _name, holds: _busy_seconds > 0 && _code == RuStoreError.None, pretends: __rustore_pretends() }, function(_code, _sdk_code, _message, _json)
    {
        if (holds) __rustore_state().busy[$ request] = 0;
        var _r = __rustore_result(_code, _sdk_code, _message);
        _r.pretend = pretends;
        var _data = undefined;
        if (_json != "")
        {
            try { _data = json_parse(_json); }
            catch (_e) { show_debug_message("GMRuStore: unreadable answer of " + request); }
        }
        if (!is_undefined(read)) read(_data, _r);
        if (!is_undefined(callback)) callback(_r);
    });
    if (_code == RuStoreError.None)
    {
        if (_busy_seconds > 0) _s.busy[$ _name] = get_timer() + _busy_seconds * 1000000;
        return _answer;
    }
    __rustore_later(_answer, _code, "", $"{_name}: {_problem}", "");
    return undefined;
}

/// @ignore Answers in the next frame, as the SDKs do
function __rustore_later(_answer, _code, _sdk_code, _message, _json, _frames = 1)
{
    call_later(_frames, time_source_units_frames, method({ answer: _answer, code: _code, sdk: _sdk_code, message: _message, json: _json },
        function() { answer(code, sdk, message, json); }));
}

/// @ignore "" when _value is a text of 1 to _max characters (0 with _empty)
function __rustore_text_problem(_value, _name, _max, _empty = false)
{
    if (!is_string(_value)) return $"{_name} must be a string";
    if (!_empty && _value == "") return $"{_name} is empty";
    return (string_length(_value) > _max) ? $"{_name} is longer than {_max} characters" : "";
}

// ---------------------------------------------------------------------------------------------------------- the store

/// @desc True where the requests work: Android, or while the pretend store runs.
/// @returns {Bool}
function rustore_is_supported() { return __rustore_native() || __rustore_pretends(); }

/// @returns {String}
function rustore_get_version() { return RUSTORE_VERSION; }

/// @desc Is this part in the build (its option in the extension is on)? True for every part while the pretend store runs.
/// @param {Enum.RuStorePart} _part
/// @returns {Bool}
function rustore_is_part_included(_part)
{
    if (!is_numeric(_part) || _part < 0 || _part > RuStorePart.Push) return false;
    var _s = __rustore_state();
    if (__rustore_pretends()) return true;
    if (!__rustore_native()) return false;
    if (is_undefined(_s.parts)) _s.parts = json_parse(__rustore_sdk_modules());
    return bool(__rustore_field(_s.parts, __rustore_part_names()[_part], false));
}

/// @desc Is the RuStore app on this phone?
/// @returns {Bool}
function rustore_is_store_installed()
{
    var _p = __rustore_state().pretend;
    if (!is_undefined(_p)) return _p.store_installed;
    return __rustore_native() && __rustore_sdk_store_installed();
}

/// @desc The package name of the app that installed this game: "ru.vk.store" is RuStore. "" when unknown.
/// @returns {String}
function rustore_get_installer()
{
    if (__rustore_pretends()) return "ru.vk.store";
    return __rustore_native() ? __rustore_sdk_installer() : "";
}

/// @desc Opens the RuStore app. Does nothing when it isn't installed.
function rustore_open_store() { __rustore_open(0); }
/// @desc Opens the RuStore app at its login.
function rustore_open_store_login() { __rustore_open(1); }
/// @desc Opens RuStore's web page that tells the player how to install the app.
function rustore_open_store_download_page() { __rustore_open(2); }

/// @ignore
function __rustore_open(_target)
{
    if (__rustore_pretends()) show_debug_message("GMRuStore pretend store: " + ["the RuStore app", "RuStore's login", "the page about installing RuStore"][_target] + " would open now");
    else if (__rustore_native()) __rustore_sdk_open(_target);
}

// ---------------------------------------------------------------------------------------------------------- payments

/// @ignore Fills _o with the fields of a purchase
function __rustore_read_purchase(_d, _o)
{
    _o.purchase_id = __rustore_field(_d, "purchase_id", "");
    _o.product_id = __rustore_field(_d, "product_id", "");
    _o.invoice_id = __rustore_field(_d, "invoice_id", "");
    _o.order_id = __rustore_field(_d, "order_id", "");
    _o.type = __rustore_word(__rustore_product_types(), __rustore_field(_d, "type", ""));
    _o.purchase_type = __rustore_word(__rustore_purchase_types(), __rustore_field(_d, "purchase_type", ""));
    _o.quantity = __rustore_field(_d, "quantity", 1);
    _o.sandbox = bool(__rustore_field(_d, "sandbox", false));
}

/// @ignore A purchase of the lists and of rustore_pay_get_purchase
function __rustore_read_full_purchase(_d, _o)
{
    __rustore_read_purchase(_d, _o);
    _o.price = __rustore_field(_d, "price", 0);
    _o.price_text = __rustore_field(_d, "price_text", "");
    _o.currency = __rustore_field(_d, "currency", "");
    _o.base_price = __rustore_field(_d, "base_price", _o.price);
    _o.discounts = __rustore_field(_d, "discounts", []); // { kind, value, promotion_code }
    _o.status_name = __rustore_field(_d, "status", "");
    _o.status = __rustore_word(__rustore_statuses(), _o.status_name);
    _o.acknowledgement = __rustore_word(__rustore_acknowledgements(), __rustore_field(_d, "acknowledgement", ""));
    _o.description = __rustore_field(_d, "description", "");
    _o.time = __rustore_field(_d, "time", 0);
    _o.developer_payload = __rustore_field(_d, "developer_payload", "");
    _o.expiration_time = __rustore_field(_d, "expiration_time", 0);
    _o.grace_period = bool(__rustore_field(_d, "grace_period", false));
    _o.subscription_token = __rustore_field(_d, "subscription_token", "");
    return _o;
}

/// @ignore
function __rustore_read_purchases(_d, _r)
{
    _r.purchases = [];
    var _list = __rustore_field(_d, "purchases", []);
    for (var _i = 0; _i < array_length(_list); _i++) array_push(_r.purchases, __rustore_read_full_purchase(_list[_i], {}));
}

/// @ignore
function __rustore_read_product(_d)
{
    var _o = {
        product_id: __rustore_field(_d, "product_id", ""),
        type: __rustore_word(__rustore_product_types(), __rustore_field(_d, "type", "")),
        title: __rustore_field(_d, "title", ""),
        description: __rustore_field(_d, "description", ""),
        price: __rustore_field(_d, "price", 0),
        price_text: __rustore_field(_d, "price_text", ""),
        currency: __rustore_field(_d, "currency", ""),
        image_url: __rustore_field(_d, "image_url", ""),
        promo_image_url: __rustore_field(_d, "promo_image_url", ""),
        periods: [],
        promotion: undefined
    };
    var _list = __rustore_field(_d, "periods", []);
    for (var _i = 0; _i < array_length(_list); _i++)
        array_push(_o.periods, { kind: __rustore_field(_list[_i], "kind", ""), duration: __rustore_field(_list[_i], "duration", ""),
            price: __rustore_field(_list[_i], "price", 0), currency: __rustore_field(_list[_i], "currency", "") });
    var _p = __rustore_field(_d, "promotion", undefined);
    if (is_struct(_p))
        _o.promotion = { code: __rustore_field(_p, "code", ""), title: __rustore_field(_p, "title", ""), kind: __rustore_field(_p, "kind", ""),
            base_price: __rustore_field(_p, "base_price", 0), discount: __rustore_field(_p, "discount", 0), discount_text: __rustore_field(_p, "discount_text", ""),
            start_time: __rustore_field(_p, "start_time", 0), end_time: __rustore_field(_p, "end_time", 0) };
    return _o;
}

/// @desc Can this game take payments on this phone now? success = yes; code tells why not.
/// @param {Function} _callback
function rustore_pay_check(_callback)
{
    var _cb = __rustore_begin("rustore_pay_check", _callback, undefined);
    if (is_undefined(_cb)) return;
    if (__rustore_pretends()) __rustore_pretend_simple(_cb); else __rustore_sdk_pay_available(_cb);
}

/// @desc Has the player signed in for payments? result.logged_in. A purchase asks for it by itself when needed.
/// @param {Function} _callback
function rustore_pay_is_user_logged_in(_callback)
{
    var _cb = __rustore_begin("rustore_pay_is_user_logged_in", _callback, function(_d, _r) { _r.logged_in = bool(__rustore_field(_d, "logged_in", false)); });
    if (is_undefined(_cb)) return;
    if (__rustore_pretends()) __rustore_pretend_pay_user(_cb); else __rustore_sdk_pay_user(_cb);
}

/// @desc The names and prices of products, for the shop. result.products
/// @param {Array<String>} _product_ids 1 to 1000
/// @param {Function} _callback
function rustore_pay_get_products(_product_ids, _callback)
{
    var _problem = "";
    if (!is_array(_product_ids) || array_length(_product_ids) < 1 || array_length(_product_ids) > 1000) _problem = "product_ids must be an array of 1 to 1000 strings";
    else for (var _i = 0; _i < array_length(_product_ids) && _problem == ""; _i++) _problem = __rustore_text_problem(_product_ids[_i], "a product id", 1000);
    var _cb = __rustore_begin("rustore_pay_get_products", _callback, function(_d, _r)
    {
        _r.products = [];
        var _list = __rustore_field(_d, "products", []);
        for (var _i = 0; _i < array_length(_list); _i++) array_push(_r.products, __rustore_read_product(_list[_i]));
    }, _problem);
    if (is_undefined(_cb)) return;
    if (__rustore_pretends()) __rustore_pretend_pay_products(_product_ids, _cb); else __rustore_sdk_pay_products(json_stringify(_product_ids), _cb);
}

/// @ignore Checks the options of a purchase: every option with its value, and error
function __rustore_purchase_options(_product_id, _options)
{
    var _r = { error: __rustore_text_problem(_product_id, "product_id", 1000), product_id: _product_id, purchase_type: RuStorePurchaseType.OneStep, quantity: 1, order_id: "",
        developer_payload: "", app_user_id: "", app_user_email: "", dark_theme: false };
    if (_r.error != "" || is_undefined(_options)) return _r;
    if (!is_struct(_options)) { _r.error = "options must be a struct"; return _r; }
    var _names = struct_get_names(_options);
    for (var _i = 0; _i < array_length(_names) && _r.error == ""; _i++)
    {
        var _n = _names[_i];
        var _v = _options[$ _n];
        switch (_n)
        {
            case "purchase_type":
                if (!is_numeric(_v) || (_v != RuStorePurchaseType.OneStep && _v != RuStorePurchaseType.TwoStep && _v != RuStorePurchaseType.TwoStepOnly))
                    _r.error = "purchase_type must be RuStorePurchaseType.OneStep, TwoStep or TwoStepOnly";
                else _r.purchase_type = _v;
                break;
            case "quantity":
                if (!is_numeric(_v) || _v < 1 || _v > 1000000 || _v != floor(_v)) _r.error = "quantity must be a whole number from 1";
                else _r.quantity = _v;
                break;
            case "order_id": _r.error = __rustore_text_problem(_v, _n, 150, true); _r.order_id = _v; break;
            case "developer_payload": _r.error = __rustore_text_problem(_v, _n, 250, true); _r.developer_payload = _v; break;
            case "app_user_id": _r.error = __rustore_text_problem(_v, _n, 128, true); _r.app_user_id = _v; break;
            case "app_user_email": _r.error = __rustore_text_problem(_v, _n, 254, true); _r.app_user_email = _v; break;
            case "dark_theme":
                if (!is_bool(_v) && !is_numeric(_v)) _r.error = "dark_theme must be true or false";
                else _r.dark_theme = bool(_v);
                break;
            default: _r.error = $"unknown option '{_n}'";
        }
    }
    return _r;
}

/// @desc Opens RuStore's payment window. success = the player paid; result has the purchase's ids. After an error ask
/// rustore_pay_get_purchase what became of it: a closed window doesn't prove that nothing was paid.
/// @param {String} _product_id
/// @param {Function} _callback
/// @param {Struct} _options { purchase_type, quantity, order_id, developer_payload, app_user_id, app_user_email, dark_theme }
function rustore_pay_purchase(_product_id, _callback, _options = undefined)
{
    var _o = __rustore_purchase_options(_product_id, _options);
    var _cb = __rustore_begin("rustore_pay_purchase", _callback, function(_d, _r) { __rustore_read_purchase(_d, _r); }, _o.error, 30);
    if (is_undefined(_cb)) return;
    if (__rustore_pretends()) { __rustore_pretend_pay_purchase(_o, _cb); return; }
    var _params = { product_id: _o.product_id, quantity: _o.quantity, order_id: _o.order_id, developer_payload: _o.developer_payload, app_user_id: _o.app_user_id,
        app_user_email: _o.app_user_email, mode: _o.purchase_type - 1, dark: _o.dark_theme };
    __rustore_sdk_pay_purchase(json_stringify(_params), _cb, __rustore_pay_step);
}

/// @ignore
function __rustore_pay_step(_json)
{
    var _f = __rustore_state().on_pay;
    if (is_undefined(_f)) return;
    var _d = json_parse(_json);
    var _name = __rustore_field(_d, "step", "");
    _f({ step: __rustore_word(__rustore_steps(), _name), step_name: _name, purchase_id: __rustore_field(_d, "purchase_id", ""),
        invoice_id: __rustore_field(_d, "invoice_id", ""), pretend: __rustore_pretends() });
}

/// @desc The steps of the running purchase: callback({ step : RuStorePayStep, step_name, purchase_id, invoice_id, pretend }).
/// Save purchase_id at RuStorePayStep.Created: with it you can ask about the purchase after a crash.
/// @param {Function} _callback undefined = none
function rustore_pay_set_step_callback(_callback)
{
    if (!is_undefined(_callback) && !is_callable(_callback)) throw ("rustore_pay_set_step_callback: the callback must be a function");
    __rustore_state().on_pay = _callback;
}

/// @desc The player's purchases. result.purchases. Call it at every start of the game: goods that were paid but not given
/// come back this way, also on a new phone.
/// @param {Function} _callback
/// @param {Struct} _filter { type : RuStoreProductType, status : RuStorePurchaseStatus (Paid, Confirmed, Active, Paused), acknowledgement : RuStoreAcknowledgement }
function rustore_pay_get_purchases(_callback, _filter = undefined)
{
    var _problem = "";
    var _type = "";
    var _status = "";
    var _ack = "";
    if (!is_undefined(_filter) && !is_struct(_filter)) _problem = "filter must be a struct";
    if (is_struct(_filter))
    {
        var _names = struct_get_names(_filter);
        for (var _i = 0; _i < array_length(_names) && _problem == ""; _i++)
        {
            var _n = _names[_i];
            var _v = _filter[$ _n];
            var _words = (_n == "type") ? __rustore_product_types() : ((_n == "status") ? __rustore_statuses() : ((_n == "acknowledgement") ? __rustore_acknowledgements() : undefined));
            if (is_undefined(_words)) _problem = $"unknown filter '{_n}'";
            else if (!is_numeric(_v) || _v < ((_n == "acknowledgement") ? 0 : 1) || _v >= array_length(_words) || _v != floor(_v)) _problem = $"filter: {_n} has no such value";
            else if (_n == "type") _type = _words[_v];
            else if (_n == "status")
            {
                _status = _words[_v];
                if (!array_contains(["PAID", "CONFIRMED", "ACTIVE", "PAUSED"], _status)) _problem = "filter: RuStore can filter by the status Paid, Confirmed, Active or Paused only";
            }
            else _ack = _words[_v];
        }
    }
    var _cb = __rustore_begin("rustore_pay_get_purchases", _callback, __rustore_read_purchases, _problem);
    if (is_undefined(_cb)) return;
    if (__rustore_pretends()) __rustore_pretend_pay_purchases(_type, _status, _ack, _cb); else __rustore_sdk_pay_purchases(_type, _status, _ack, _cb);
}

/// @desc One purchase, in any state. result.purchase, undefined after an error.
/// @param {String} _purchase_id
/// @param {Function} _callback
function rustore_pay_get_purchase(_purchase_id, _callback)
{
    var _cb = __rustore_begin("rustore_pay_get_purchase", _callback, function(_d, _r) { _r.purchase = is_undefined(_d) ? undefined : __rustore_read_full_purchase(_d, {}); },
        __rustore_text_problem(_purchase_id, "purchase_id", 1000));
    if (is_undefined(_cb)) return;
    if (__rustore_pretends()) __rustore_pretend_pay_purchase_info(_purchase_id, _cb); else __rustore_sdk_pay_purchase_info(_purchase_id, _cb);
}

/// @desc Takes the held money of a two-step purchase (status Paid). Give the goods first.
/// @param {String} _purchase_id
/// @param {Function} _callback
/// @param {String} _developer_payload "" = keep the one of the purchase
function rustore_pay_confirm(_purchase_id, _callback, _developer_payload = "")
{
    var _problem = __rustore_text_problem(_purchase_id, "purchase_id", 1000);
    if (_problem == "") _problem = __rustore_text_problem(_developer_payload, "developer_payload", 250, true);
    var _cb = __rustore_begin("rustore_pay_confirm", _callback, undefined, _problem);
    if (is_undefined(_cb)) return;
    if (__rustore_pretends()) __rustore_pretend_pay_finish(_purchase_id, true, _developer_payload, _cb); else __rustore_sdk_pay_confirm(_purchase_id, _developer_payload, _cb);
}

/// @desc Gives the held money of a two-step purchase (status Paid) back to the player.
/// @param {String} _purchase_id
/// @param {Function} _callback
function rustore_pay_cancel(_purchase_id, _callback)
{
    var _cb = __rustore_begin("rustore_pay_cancel", _callback, undefined, __rustore_text_problem(_purchase_id, "purchase_id", 1000));
    if (is_undefined(_cb)) return;
    if (__rustore_pretends()) __rustore_pretend_pay_finish(_purchase_id, false, "", _cb); else __rustore_sdk_pay_cancel(_purchase_id, _cb);
}

/// @desc Writes on the purchase that the player got the goods (or not yet). It moves no money: it is your own note, and
/// rustore_pay_get_purchases can filter by it. result.acknowledgement
/// @param {String} _purchase_id
/// @param {Function} _callback
/// @param {Bool} _done
/// @param {String} _developer_payload "" = keep the one of the purchase
function rustore_pay_acknowledge(_purchase_id, _callback, _done = true, _developer_payload = "")
{
    var _problem = __rustore_text_problem(_purchase_id, "purchase_id", 1000);
    if (_problem == "") _problem = __rustore_text_problem(_developer_payload, "developer_payload", 250, true);
    if (_problem == "" && !is_bool(_done) && !is_numeric(_done)) _problem = "done must be true or false";
    var _cb = __rustore_begin("rustore_pay_acknowledge", _callback,
        function(_d, _r) { _r.acknowledgement = __rustore_word(__rustore_acknowledgements(), __rustore_field(_d, "acknowledgement", "")); }, _problem);
    if (is_undefined(_cb)) return;
    if (__rustore_pretends()) __rustore_pretend_pay_acknowledge(_purchase_id, bool(_done), _developer_payload, _cb);
    else __rustore_sdk_pay_acknowledge(_purchase_id, bool(_done), _developer_payload, _cb);
}

/// @desc Subscriptions bought with RuStore's old BillingClient SDK, for games that used it before. result.purchases
/// @param {Function} _callback
function rustore_pay_get_old_subscriptions(_callback)
{
    var _cb = __rustore_begin("rustore_pay_get_old_subscriptions", _callback, __rustore_read_purchases);
    if (is_undefined(_cb)) return;
    if (__rustore_pretends()) __rustore_pretend_simple(_cb, "{\"purchases\":[]}"); else __rustore_sdk_pay_old_subscriptions(_cb);
}

// ----------------------------------------------------------------------------------------------------------- reviews

/// @desc Loads the review form a little before it is needed, so it opens without a wait. It stays good for 4 minutes.
/// @param {Function} _callback
function rustore_review_prepare(_callback)
{
    var _cb = __rustore_begin("rustore_review_prepare", _callback, undefined);
    if (is_undefined(_cb)) return;
    if (__rustore_pretends()) __rustore_pretend_review(false, _cb); else __rustore_sdk_review_prepare(_cb);
}

/// @desc Asks the player for a rating in RuStore's own window. success = the window was closed, also without a rating: it
/// never tells which. Go on with the game after any answer, and show no error.
/// @param {Function} _callback
function rustore_review_show(_callback)
{
    var _cb = __rustore_begin("rustore_review_show", _callback, undefined, "", 30);
    if (is_undefined(_cb)) return;
    if (__rustore_pretends()) __rustore_pretend_review(true, _cb); else __rustore_sdk_review_show(_cb);
}

// ----------------------------------------------------------------------------------------------------------- updates

/// @ignore
function __rustore_update_problem(_type) { return (is_numeric(_type) && (_type == 0 || _type == 1 || _type == 2)) ? "" : "type must be a RuStoreUpdateType"; }

/// @desc Is there a newer version? result: available (bool), availability, status, version_name, version_code, file_size,
/// priority (0 to 5), updated_at, whats_new, immediate_allowed, silent_allowed
/// @param {Function} _callback
function rustore_update_check(_callback)
{
    var _cb = __rustore_begin("rustore_update_check", _callback, function(_d, _r)
    {
        _r.availability = __rustore_field(_d, "availability", RuStoreUpdateAvailability.Unknown);
        _r.available = _r.availability == RuStoreUpdateAvailability.Available;
        _r.status = __rustore_field(_d, "status", RuStoreUpdateStatus.Unknown);
        _r.version_name = __rustore_field(_d, "version_name", "");
        _r.version_code = __rustore_field(_d, "version_code", 0);
        _r.file_size = __rustore_field(_d, "file_size", 0);
        _r.priority = __rustore_field(_d, "priority", 0);
        _r.updated_at = __rustore_field(_d, "updated_at", "");
        _r.whats_new = __rustore_field(_d, "whats_new", "");
        _r.immediate_allowed = bool(__rustore_field(_d, "immediate_allowed", false));
        _r.silent_allowed = bool(__rustore_field(_d, "silent_allowed", false));
    });
    if (is_undefined(_cb)) return;
    if (__rustore_pretends()) __rustore_pretend_update_check(_cb); else __rustore_sdk_update_check(_cb);
}

/// @desc Starts the update. success = the player agreed and the download starts; its progress comes to the function of
/// rustore_update_set_callback. At RuStoreUpdateStatus.Downloaded call rustore_update_install (not after Immediate).
/// @param {Enum.RuStoreUpdateType} _type
/// @param {Function} _callback
function rustore_update_start(_type, _callback)
{
    var _cb = __rustore_begin("rustore_update_start", _callback, undefined, __rustore_update_problem(_type), 30);
    if (is_undefined(_cb)) return;
    __rustore_update_listen();
    if (__rustore_pretends()) __rustore_pretend_update_start(_type, _cb); else __rustore_sdk_update_start(_type, _cb);
}

/// @desc Installs the downloaded update. The game closes: save first. After Flexible it starts again by itself.
/// @param {Enum.RuStoreUpdateType} _type the same as in rustore_update_start
/// @param {Function} _callback mostly for errors
function rustore_update_install(_type, _callback)
{
    var _cb = __rustore_begin("rustore_update_install", _callback, undefined, __rustore_update_problem(_type));
    if (is_undefined(_cb)) return;
    if (__rustore_pretends()) __rustore_pretend_update_install(_cb); else __rustore_sdk_update_install(_type, _cb);
}

/// @desc The progress of an update: callback({ status : RuStoreUpdateStatus, bytes, total_bytes, install_error, pretend })
/// @param {Function} _callback undefined = none
function rustore_update_set_callback(_callback)
{
    if (!is_undefined(_callback) && !is_callable(_callback)) throw ("rustore_update_set_callback: the callback must be a function");
    __rustore_state().on_update = _callback;
    if (!is_undefined(_callback)) __rustore_update_listen();
}

/// @ignore
function __rustore_update_listen()
{
    var _s = __rustore_state();
    if (_s.update_listens || !__rustore_native() || __rustore_pretends()) return;
    _s.update_listens = true;
    __rustore_sdk_update_listen(__rustore_update_event);
}

/// @ignore
function __rustore_update_event(_json)
{
    var _f = __rustore_state().on_update;
    if (is_undefined(_f)) return;
    var _d = json_parse(_json);
    _f({ status: __rustore_field(_d, "status", 0), bytes: __rustore_field(_d, "bytes", 0), total_bytes: __rustore_field(_d, "total_bytes", 0),
        install_error: __rustore_field(_d, "install_error", 0), pretend: __rustore_pretends() });
}

// ----------------------------------------------------------------------------------------------------- remote config

/// @desc Connects to remote config. Once per start of the game. The options choose which values this player gets.
/// @param {String} _app_id the app's ID in RuStore's remote config
/// @param {Function} _callback
/// @param {Struct} _options texts: account, language, device_id, device_model, os_version, app_version, app_build,
/// environment ("alpha", "beta" or "release")
function rustore_config_start(_app_id, _callback, _options = undefined)
{
    static _allowed = ["account", "language", "device_id", "device_model", "os_version", "app_version", "app_build", "environment"];
    var _problem = __rustore_text_problem(_app_id, "app_id", 200);
    if (_problem == "" && !is_undefined(_options) && !is_struct(_options)) _problem = "options must be a struct";
    if (is_struct(_options))
    {
        var _names = struct_get_names(_options);
        for (var _i = 0; _i < array_length(_names) && _problem == ""; _i++)
        {
            if (!array_contains(_allowed, _names[_i])) _problem = $"unknown option '{_names[_i]}'";
            else _problem = __rustore_text_problem(_options[$ _names[_i]], _names[_i], 500, true);
            if (_problem == "" && _names[_i] == "environment" && !array_contains(["", "alpha", "beta", "release"], _options[$ "environment"]))
                _problem = "environment must be 'alpha', 'beta' or 'release'";
        }
    }
    var _cb = __rustore_begin("rustore_config_start", _callback, undefined, _problem);
    if (is_undefined(_cb)) return;
    if (__rustore_pretends()) __rustore_pretend_config_start(_cb); else __rustore_sdk_config_start(_app_id, is_undefined(_options) ? "{}" : json_stringify(_options), _cb);
}

/// @desc Gets the values of these keys from the server. result.count = how many exist. Read them with rustore_config_get.
/// @param {Array<String>} _keys
/// @param {Function} _callback
function rustore_config_fetch(_keys, _callback)
{
    var _problem = (is_array(_keys) && array_length(_keys) > 0) ? "" : "keys must be an array of strings";
    if (_problem == "") for (var _i = 0; _i < array_length(_keys) && _problem == ""; _i++) _problem = __rustore_text_problem(_keys[_i], "a key", 1000);
    var _cb = __rustore_begin("rustore_config_fetch", _callback, function(_d, _r)
    {
        var _list = __rustore_field(_d, "values", []);
        _r.count = array_length(_list);
        var _s = __rustore_state();
        if (_r.success) _s.config = {}; // after an error the old values stay
        for (var _i = 0; _i < _r.count; _i++) _s.config[$ "k_" + _list[_i][0]] = _list[_i][1];
    }, _problem);
    if (is_undefined(_cb)) return;
    if (__rustore_pretends()) __rustore_pretend_config_fetch(_keys, _cb); else __rustore_sdk_config_fetch(json_stringify(_keys), _cb);
}

/// @desc A value of the last rustore_config_fetch as text, or _default when it isn't there.
/// @param {String} _key
/// @param {Any} _default
function rustore_config_get(_key, _default = "") { return __rustore_state().config[$ "k_" + string(_key)] ?? _default; }

/// @desc The same as a number: _default when it isn't there or isn't a number. "true" is 1 and "false" is 0.
/// @param {String} _key
/// @param {Real} _default
/// @returns {Real}
function rustore_config_get_real(_key, _default = 0)
{
    var _v = __rustore_state().config[$ "k_" + string(_key)];
    if (is_undefined(_v)) return _default;
    if (_v == "true") return 1;
    if (_v == "false") return 0;
    try { _v = real(_v); }
    catch (_e) { return _default; }
    return is_nan(_v) ? _default : _v; // HTML5 answers NaN where the others throw
}

// -------------------------------------------------------------------------------------------------- install referrer

/// @desc Which link the install came from. result: found, referrer (the text of the link), click_time, install_time (this
/// phone's clock), click_time_server, install_time_server (RuStore's clock), from_rustore. Kept for 90 days.
/// @param {Function} _callback
function rustore_referrer_get(_callback)
{
    var _cb = __rustore_begin("rustore_referrer_get", _callback, function(_d, _r)
    {
        _r.found = bool(__rustore_field(_d, "found", false));
        _r.referrer = __rustore_field(_d, "referrer", "");
        _r.click_time = __rustore_field(_d, "click_time", 0);
        _r.install_time = __rustore_field(_d, "install_time", 0);
        _r.click_time_server = __rustore_field(_d, "click_time_server", 0);
        _r.install_time_server = __rustore_field(_d, "install_time_server", 0);
        _r.from_rustore = bool(__rustore_field(_d, "from_rustore", false));
    });
    if (is_undefined(_cb)) return;
    if (__rustore_pretends()) __rustore_pretend_referrer(_cb); else __rustore_sdk_referrer(_cb);
}

// ----------------------------------------------------------------------------------------------------- push messages

/// @desc Can this phone get push messages from RuStore? success = yes; code tells why not.
/// @param {Function} _callback
function rustore_push_check(_callback)
{
    var _cb = __rustore_begin("rustore_push_check", _callback, undefined);
    if (is_undefined(_cb)) return;
    if (__rustore_pretends()) __rustore_pretend_push(_cb); else __rustore_sdk_push_available(_cb);
}

/// @desc The address of this phone for your server's messages. result.token. A new one comes to rustore_push_set_callback.
/// @param {Function} _callback
function rustore_push_get_token(_callback)
{
    var _cb = __rustore_begin("rustore_push_get_token", _callback, function(_d, _r) { _r.token = __rustore_field(_d, "token", ""); });
    if (is_undefined(_cb)) return;
    if (__rustore_pretends()) __rustore_pretend_push(_cb, "{\"token\":\"pretend-token\"}"); else __rustore_sdk_push_token(_cb);
}

/// @desc Ends the messages to this phone until the next rustore_push_get_token.
/// @param {Function} _callback
function rustore_push_delete_token(_callback)
{
    var _cb = __rustore_begin("rustore_push_delete_token", _callback, undefined);
    if (is_undefined(_cb)) return;
    if (__rustore_pretends()) __rustore_pretend_push(_cb); else __rustore_sdk_push_delete_token(_cb);
}

/// @desc Gets the messages that your server sends to a topic.
/// @param {String} _topic
/// @param {Function} _callback
function rustore_push_subscribe(_topic, _callback) { __rustore_push_topic("rustore_push_subscribe", _topic, true, _callback); }
/// @param {String} _topic
/// @param {Function} _callback
function rustore_push_unsubscribe(_topic, _callback) { __rustore_push_topic("rustore_push_unsubscribe", _topic, false, _callback); }

/// @ignore
function __rustore_push_topic(_name, _topic, _on, _callback)
{
    var _cb = __rustore_begin(_name, _callback, undefined, __rustore_text_problem(_topic, "topic", 900));
    if (is_undefined(_cb)) return;
    if (__rustore_pretends()) __rustore_pretend_push(_cb); else __rustore_sdk_push_topic(_topic, _on, _cb);
}

/// @desc What comes from push: callback(event). event.kind is "message" (message_id, from, data, shown, title, body,
/// image_url, click_action), "token" (token: send it to your server), "deleted" or "error" (code, sdk_code, message).
/// Messages that came since the game's process started wait for this function.
/// @param {Function} _callback undefined = none
function rustore_push_set_callback(_callback)
{
    if (!is_undefined(_callback) && !is_callable(_callback)) throw ("rustore_push_set_callback: the callback must be a function");
    var _s = __rustore_state();
    _s.on_push = _callback;
    if (_s.push_listens || is_undefined(_callback) || !__rustore_native()) return;
    _s.push_listens = true;
    __rustore_sdk_push_listen(__rustore_push_event);
}

/// @ignore
function __rustore_push_event(_json)
{
    var _f = __rustore_state().on_push;
    if (is_undefined(_f)) return;
    var _d = json_parse(_json);
    var _code = __rustore_field(_d, "code", RuStoreError.None);
    _f({ kind: __rustore_field(_d, "kind", ""), message_id: __rustore_field(_d, "message_id", ""), from: __rustore_field(_d, "from", ""), data: __rustore_field(_d, "data", {}),
        shown: bool(__rustore_field(_d, "shown", false)), title: __rustore_field(_d, "title", ""), body: __rustore_field(_d, "body", ""),
        image_url: __rustore_field(_d, "image_url", ""), click_action: __rustore_field(_d, "click_action", ""), token: __rustore_field(_d, "token", ""),
        code: _code, code_name: rustore_error_name(_code), sdk_code: __rustore_field(_d, "sdk_code", ""), message: __rustore_field(_d, "message", ""),
        pretend: __rustore_pretends() });
}

// ------------------------------------------------------------------------------------------------------------- names

/// @param {Enum.RuStoreError} _code
/// @returns {String}
function rustore_error_name(_code)
{
    switch (_code)
    {
        case RuStoreError.None: return "None";
        case RuStoreError.StoreNotInstalled: return "StoreNotInstalled";
        case RuStoreError.StoreOutdated: return "StoreOutdated";
        case RuStoreError.NotLoggedIn: return "NotLoggedIn";
        case RuStoreError.UserBanned: return "UserBanned";
        case RuStoreError.GameBanned: return "GameBanned";
        case RuStoreError.Cancelled: return "Cancelled";
        case RuStoreError.Network: return "Network";
        case RuStoreError.StoreUnavailable: return "StoreUnavailable";
        case RuStoreError.PaymentFailed: return "PaymentFailed";
        case RuStoreError.Misconfigured: return "Misconfigured";
        case RuStoreError.RequestLimit: return "RequestLimit";
        case RuStoreError.AlreadyReviewed: return "AlreadyReviewed";
        case RuStoreError.InstallFailed: return "InstallFailed";
        case RuStoreError.AlreadyOwned: return "AlreadyOwned";
        case RuStoreError.ProductNotFound: return "ProductNotFound";
        case RuStoreError.PurchaseNotFound: return "PurchaseNotFound";
        case RuStoreError.UnfinishedPurchase: return "UnfinishedPurchase";
        case RuStoreError.WrongState: return "WrongState";
        case RuStoreError.Security: return "Security";
        case RuStoreError.NotSupported: return "NotSupported";
        case RuStoreError.InvalidArgument: return "InvalidArgument";
        case RuStoreError.NotIncluded: return "NotIncluded";
        case RuStoreError.NoActivity: return "NoActivity";
        case RuStoreError.Busy: return "Busy";
        case RuStoreError.NotReady: return "NotReady";
        case RuStoreError.SdkError: return "SdkError";
    }
    return "Unknown";
}
