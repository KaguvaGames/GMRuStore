// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName};

import java.nio.ByteBuffer;
import java.util.*;
import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMFunction;
import ${YYAndroidPackageName}.GMExtWire.GMValue;

public abstract class GMRuStoreInternal extends RunnerSocial implements GMRuStoreInterface {

    private final GMExtWire.DispatchQueue __dispatch_queue = new GMExtWire.DispatchQueue();
    public double __EXT_NATIVE__GMRuStore_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __dispatch_queue.fetch(__ret_buffer);
    }

    public String __EXT_NATIVE____rustore_sdk_modules()
    {
        String __result = __rustore_sdk_modules();
        return __result;
    }

    public double __EXT_NATIVE____rustore_sdk_store_installed()
    {
        boolean __result = __rustore_sdk_store_installed();
        return __result ? 1.0 : 0.0;
    }

    public String __EXT_NATIVE____rustore_sdk_installer()
    {
        String __result = __rustore_sdk_installer();
        return __result;
    }

    public double __EXT_NATIVE____rustore_sdk_open(double target)
    {
        __rustore_sdk_open((int)target);
        return 0;
    }

    public double __EXT_NATIVE____rustore_sdk_pay_available(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        __rustore_sdk_pay_available(callback);
        return 0;
    }

    public double __EXT_NATIVE____rustore_sdk_pay_user(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        __rustore_sdk_pay_user(callback);
        return 0;
    }

    public double __EXT_NATIVE____rustore_sdk_pay_products(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: ids, type: String
        String ids = GMExtWire.readString(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        __rustore_sdk_pay_products(ids, callback);
        return 0;
    }

    public double __EXT_NATIVE____rustore_sdk_pay_purchase(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: params, type: String
        String params = GMExtWire.readString(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        // field: on_event, type: Function
        GMFunction on_event = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        __rustore_sdk_pay_purchase(params, callback, on_event);
        return 0;
    }

    public double __EXT_NATIVE____rustore_sdk_pay_purchases(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: product_type, type: String
        String product_type = GMExtWire.readString(__arg_buffer);

        // field: status, type: String
        String status = GMExtWire.readString(__arg_buffer);

        // field: acknowledgement, type: String
        String acknowledgement = GMExtWire.readString(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        __rustore_sdk_pay_purchases(product_type, status, acknowledgement, callback);
        return 0;
    }

    public double __EXT_NATIVE____rustore_sdk_pay_purchase_info(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: purchase_id, type: String
        String purchase_id = GMExtWire.readString(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        __rustore_sdk_pay_purchase_info(purchase_id, callback);
        return 0;
    }

    public double __EXT_NATIVE____rustore_sdk_pay_confirm(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: purchase_id, type: String
        String purchase_id = GMExtWire.readString(__arg_buffer);

        // field: developer_payload, type: String
        String developer_payload = GMExtWire.readString(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        __rustore_sdk_pay_confirm(purchase_id, developer_payload, callback);
        return 0;
    }

    public double __EXT_NATIVE____rustore_sdk_pay_cancel(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: purchase_id, type: String
        String purchase_id = GMExtWire.readString(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        __rustore_sdk_pay_cancel(purchase_id, callback);
        return 0;
    }

    public double __EXT_NATIVE____rustore_sdk_pay_acknowledge(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: purchase_id, type: String
        String purchase_id = GMExtWire.readString(__arg_buffer);

        // field: acknowledged, type: Bool
        boolean acknowledged = GMExtWire.readBool(__arg_buffer);

        // field: developer_payload, type: String
        String developer_payload = GMExtWire.readString(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        __rustore_sdk_pay_acknowledge(purchase_id, acknowledged, developer_payload, callback);
        return 0;
    }

    public double __EXT_NATIVE____rustore_sdk_pay_old_subscriptions(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        __rustore_sdk_pay_old_subscriptions(callback);
        return 0;
    }

    public double __EXT_NATIVE____rustore_sdk_review_prepare(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        __rustore_sdk_review_prepare(callback);
        return 0;
    }

    public double __EXT_NATIVE____rustore_sdk_review_show(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        __rustore_sdk_review_show(callback);
        return 0;
    }

    public double __EXT_NATIVE____rustore_sdk_update_check(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        __rustore_sdk_update_check(callback);
        return 0;
    }

    public double __EXT_NATIVE____rustore_sdk_update_start(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: kind, type: Int32
        int kind = GMExtWire.readI32(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        __rustore_sdk_update_start(kind, callback);
        return 0;
    }

    public double __EXT_NATIVE____rustore_sdk_update_install(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: kind, type: Int32
        int kind = GMExtWire.readI32(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        __rustore_sdk_update_install(kind, callback);
        return 0;
    }

    public double __EXT_NATIVE____rustore_sdk_update_listen(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: on_event, type: Function
        GMFunction on_event = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        __rustore_sdk_update_listen(on_event);
        return 0;
    }

    public double __EXT_NATIVE____rustore_sdk_config_start(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: app_id, type: String
        String app_id = GMExtWire.readString(__arg_buffer);

        // field: options, type: String
        String options = GMExtWire.readString(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        __rustore_sdk_config_start(app_id, options, callback);
        return 0;
    }

    public double __EXT_NATIVE____rustore_sdk_config_fetch(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: keys, type: String
        String keys = GMExtWire.readString(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        __rustore_sdk_config_fetch(keys, callback);
        return 0;
    }

    public double __EXT_NATIVE____rustore_sdk_referrer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        __rustore_sdk_referrer(callback);
        return 0;
    }

    public double __EXT_NATIVE____rustore_sdk_push_available(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        __rustore_sdk_push_available(callback);
        return 0;
    }

    public double __EXT_NATIVE____rustore_sdk_push_token(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        __rustore_sdk_push_token(callback);
        return 0;
    }

    public double __EXT_NATIVE____rustore_sdk_push_delete_token(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        __rustore_sdk_push_delete_token(callback);
        return 0;
    }

    public double __EXT_NATIVE____rustore_sdk_push_topic(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: topic, type: String
        String topic = GMExtWire.readString(__arg_buffer);

        // field: subscribe, type: Bool
        boolean subscribe = GMExtWire.readBool(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        __rustore_sdk_push_topic(topic, subscribe, callback);
        return 0;
    }

    public double __EXT_NATIVE____rustore_sdk_push_listen(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: on_event, type: Function
        GMFunction on_event = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        __rustore_sdk_push_listen(on_event);
        return 0;
    }

}