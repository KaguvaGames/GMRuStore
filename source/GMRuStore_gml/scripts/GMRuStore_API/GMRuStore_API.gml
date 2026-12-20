// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

// #####################################################################
// # Constructors
// #####################################################################

// #####################################################################
// # Codecs
// #####################################################################

// #####################################################################
// # Functions
// #####################################################################

// Skipping function __rustore_sdk_modules (no wrapper is required)


// Skipping function __rustore_sdk_store_installed (no wrapper is required)


// Skipping function __rustore_sdk_installer (no wrapper is required)


// Skipping function __rustore_sdk_open (no wrapper is required)


/**
 * @param {Function} _callback
 */
function __rustore_sdk_pay_available(_callback)
{
    var __available__ = __GMRuStore_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRuStore_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = ____rustore_sdk_pay_available(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Function} _callback
 */
function __rustore_sdk_pay_user(_callback)
{
    var __available__ = __GMRuStore_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRuStore_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = ____rustore_sdk_pay_user(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _ids
 * @param {Function} _callback
 */
function __rustore_sdk_pay_products(_ids, _callback)
{
    var __available__ = __GMRuStore_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRuStore_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _ids, type: String
    if (!is_string(_ids)) show_error($"{_GMFUNCTION_} :: _ids expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_ids));
    buffer_write(__args_buffer__, buffer_string, _ids);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = ____rustore_sdk_pay_products(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _params
 * @param {Function} _callback
 * @param {Function} _on_event
 */
function __rustore_sdk_pay_purchase(_params, _callback, _on_event)
{
    var __available__ = __GMRuStore_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRuStore_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _params, type: String
    if (!is_string(_params)) show_error($"{_GMFUNCTION_} :: _params expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_params));
    buffer_write(__args_buffer__, buffer_string, _params);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    // param: _on_event, type: Function
    if (!is_callable(_on_event)) show_error($"{_GMFUNCTION_} :: _on_event expected callable type", true);
    var _on_event_handle = __ext_core_function_register(_on_event, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _on_event_handle);

    var __return_value__ = ____rustore_sdk_pay_purchase(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _product_type
 * @param {String} _status
 * @param {String} _acknowledgement
 * @param {Function} _callback
 */
function __rustore_sdk_pay_purchases(_product_type, _status, _acknowledgement, _callback)
{
    var __available__ = __GMRuStore_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRuStore_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _product_type, type: String
    if (!is_string(_product_type)) show_error($"{_GMFUNCTION_} :: _product_type expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_product_type));
    buffer_write(__args_buffer__, buffer_string, _product_type);

    // param: _status, type: String
    if (!is_string(_status)) show_error($"{_GMFUNCTION_} :: _status expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_status));
    buffer_write(__args_buffer__, buffer_string, _status);

    // param: _acknowledgement, type: String
    if (!is_string(_acknowledgement)) show_error($"{_GMFUNCTION_} :: _acknowledgement expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_acknowledgement));
    buffer_write(__args_buffer__, buffer_string, _acknowledgement);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = ____rustore_sdk_pay_purchases(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _purchase_id
 * @param {Function} _callback
 */
function __rustore_sdk_pay_purchase_info(_purchase_id, _callback)
{
    var __available__ = __GMRuStore_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRuStore_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _purchase_id, type: String
    if (!is_string(_purchase_id)) show_error($"{_GMFUNCTION_} :: _purchase_id expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_purchase_id));
    buffer_write(__args_buffer__, buffer_string, _purchase_id);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = ____rustore_sdk_pay_purchase_info(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _purchase_id
 * @param {String} _developer_payload
 * @param {Function} _callback
 */
function __rustore_sdk_pay_confirm(_purchase_id, _developer_payload, _callback)
{
    var __available__ = __GMRuStore_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRuStore_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _purchase_id, type: String
    if (!is_string(_purchase_id)) show_error($"{_GMFUNCTION_} :: _purchase_id expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_purchase_id));
    buffer_write(__args_buffer__, buffer_string, _purchase_id);

    // param: _developer_payload, type: String
    if (!is_string(_developer_payload)) show_error($"{_GMFUNCTION_} :: _developer_payload expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_developer_payload));
    buffer_write(__args_buffer__, buffer_string, _developer_payload);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = ____rustore_sdk_pay_confirm(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _purchase_id
 * @param {Function} _callback
 */
function __rustore_sdk_pay_cancel(_purchase_id, _callback)
{
    var __available__ = __GMRuStore_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRuStore_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _purchase_id, type: String
    if (!is_string(_purchase_id)) show_error($"{_GMFUNCTION_} :: _purchase_id expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_purchase_id));
    buffer_write(__args_buffer__, buffer_string, _purchase_id);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = ____rustore_sdk_pay_cancel(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _purchase_id
 * @param {Bool} _acknowledged
 * @param {String} _developer_payload
 * @param {Function} _callback
 */
function __rustore_sdk_pay_acknowledge(_purchase_id, _acknowledged, _developer_payload, _callback)
{
    var __available__ = __GMRuStore_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRuStore_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _purchase_id, type: String
    if (!is_string(_purchase_id)) show_error($"{_GMFUNCTION_} :: _purchase_id expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_purchase_id));
    buffer_write(__args_buffer__, buffer_string, _purchase_id);

    // param: _acknowledged, type: Bool
    if (!is_bool(_acknowledged)) show_error($"{_GMFUNCTION_} :: _acknowledged expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _acknowledged);

    // param: _developer_payload, type: String
    if (!is_string(_developer_payload)) show_error($"{_GMFUNCTION_} :: _developer_payload expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_developer_payload));
    buffer_write(__args_buffer__, buffer_string, _developer_payload);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = ____rustore_sdk_pay_acknowledge(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Function} _callback
 */
function __rustore_sdk_pay_old_subscriptions(_callback)
{
    var __available__ = __GMRuStore_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRuStore_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = ____rustore_sdk_pay_old_subscriptions(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Function} _callback
 */
function __rustore_sdk_review_prepare(_callback)
{
    var __available__ = __GMRuStore_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRuStore_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = ____rustore_sdk_review_prepare(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Function} _callback
 */
function __rustore_sdk_review_show(_callback)
{
    var __available__ = __GMRuStore_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRuStore_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = ____rustore_sdk_review_show(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Function} _callback
 */
function __rustore_sdk_update_check(_callback)
{
    var __available__ = __GMRuStore_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRuStore_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = ____rustore_sdk_update_check(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _kind
 * @param {Function} _callback
 */
function __rustore_sdk_update_start(_kind, _callback)
{
    var __available__ = __GMRuStore_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRuStore_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _kind, type: Int32
    if (!is_numeric(_kind)) show_error($"{_GMFUNCTION_} :: _kind expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _kind);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = ____rustore_sdk_update_start(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _kind
 * @param {Function} _callback
 */
function __rustore_sdk_update_install(_kind, _callback)
{
    var __available__ = __GMRuStore_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRuStore_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _kind, type: Int32
    if (!is_numeric(_kind)) show_error($"{_GMFUNCTION_} :: _kind expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _kind);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = ____rustore_sdk_update_install(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Function} _on_event
 */
function __rustore_sdk_update_listen(_on_event)
{
    var __available__ = __GMRuStore_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRuStore_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _on_event, type: Function
    if (!is_callable(_on_event)) show_error($"{_GMFUNCTION_} :: _on_event expected callable type", true);
    var _on_event_handle = __ext_core_function_register(_on_event, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _on_event_handle);

    var __return_value__ = ____rustore_sdk_update_listen(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _app_id
 * @param {String} _options
 * @param {Function} _callback
 */
function __rustore_sdk_config_start(_app_id, _options, _callback)
{
    var __available__ = __GMRuStore_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRuStore_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _app_id, type: String
    if (!is_string(_app_id)) show_error($"{_GMFUNCTION_} :: _app_id expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_app_id));
    buffer_write(__args_buffer__, buffer_string, _app_id);

    // param: _options, type: String
    if (!is_string(_options)) show_error($"{_GMFUNCTION_} :: _options expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_options));
    buffer_write(__args_buffer__, buffer_string, _options);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = ____rustore_sdk_config_start(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _keys
 * @param {Function} _callback
 */
function __rustore_sdk_config_fetch(_keys, _callback)
{
    var __available__ = __GMRuStore_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRuStore_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _keys, type: String
    if (!is_string(_keys)) show_error($"{_GMFUNCTION_} :: _keys expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_keys));
    buffer_write(__args_buffer__, buffer_string, _keys);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = ____rustore_sdk_config_fetch(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Function} _callback
 */
function __rustore_sdk_referrer(_callback)
{
    var __available__ = __GMRuStore_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRuStore_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = ____rustore_sdk_referrer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Function} _callback
 */
function __rustore_sdk_push_available(_callback)
{
    var __available__ = __GMRuStore_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRuStore_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = ____rustore_sdk_push_available(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Function} _callback
 */
function __rustore_sdk_push_token(_callback)
{
    var __available__ = __GMRuStore_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRuStore_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = ____rustore_sdk_push_token(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Function} _callback
 */
function __rustore_sdk_push_delete_token(_callback)
{
    var __available__ = __GMRuStore_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRuStore_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = ____rustore_sdk_push_delete_token(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _topic
 * @param {Bool} _subscribe
 * @param {Function} _callback
 */
function __rustore_sdk_push_topic(_topic, _subscribe, _callback)
{
    var __available__ = __GMRuStore_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRuStore_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _topic, type: String
    if (!is_string(_topic)) show_error($"{_GMFUNCTION_} :: _topic expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_topic));
    buffer_write(__args_buffer__, buffer_string, _topic);

    // param: _subscribe, type: Bool
    if (!is_bool(_subscribe)) show_error($"{_GMFUNCTION_} :: _subscribe expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _subscribe);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = ____rustore_sdk_push_topic(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Function} _on_event
 */
function __rustore_sdk_push_listen(_on_event)
{
    var __available__ = __GMRuStore_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRuStore_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _on_event, type: Function
    if (!is_callable(_on_event)) show_error($"{_GMFUNCTION_} :: _on_event expected callable type", true);
    var _on_event_handle = __ext_core_function_register(_on_event, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _on_event_handle);

    var __return_value__ = ____rustore_sdk_push_listen(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/// @ignore
function __GMRuStore_get_decoders()
{
    static __decoders__ = [];
    return __decoders__;
}
/// @ignore
function __GMRuStore_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(__GMRuStore_invocation_handler, __GMRuStore_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMRuStore_is_available()
{
    static __available__ = extension_exists("GMRuStore");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export __rustore_sdk_pay_available, __rustore_sdk_pay_user, __rustore_sdk_pay_products, __rustore_sdk_pay_purchase, __rustore_sdk_pay_purchases, __rustore_sdk_pay_purchase_info, __rustore_sdk_pay_confirm, __rustore_sdk_pay_cancel, __rustore_sdk_pay_acknowledge, __rustore_sdk_pay_old_subscriptions, __rustore_sdk_review_prepare, __rustore_sdk_review_show, __rustore_sdk_update_check, __rustore_sdk_update_start, __rustore_sdk_update_install, __rustore_sdk_update_listen, __rustore_sdk_config_start, __rustore_sdk_config_fetch, __rustore_sdk_referrer, __rustore_sdk_push_available, __rustore_sdk_push_token, __rustore_sdk_push_delete_token, __rustore_sdk_push_topic, __rustore_sdk_push_listen
