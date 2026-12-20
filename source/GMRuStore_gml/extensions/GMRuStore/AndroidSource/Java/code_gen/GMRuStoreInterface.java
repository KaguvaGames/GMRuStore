// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName};
import ${YYAndroidPackageName}.GMExtWire.GMFunction;
import ${YYAndroidPackageName}.GMExtWire.GMValue;

public interface GMRuStoreInterface {
    public String __rustore_sdk_modules();
    public boolean __rustore_sdk_store_installed();
    public String __rustore_sdk_installer();
    public void __rustore_sdk_open(int target);
    public void __rustore_sdk_pay_available(GMFunction callback);
    public void __rustore_sdk_pay_user(GMFunction callback);
    public void __rustore_sdk_pay_products(String ids, GMFunction callback);
    public void __rustore_sdk_pay_purchase(String params, GMFunction callback, GMFunction on_event);
    public void __rustore_sdk_pay_purchases(String product_type, String status, String acknowledgement, GMFunction callback);
    public void __rustore_sdk_pay_purchase_info(String purchase_id, GMFunction callback);
    public void __rustore_sdk_pay_confirm(String purchase_id, String developer_payload, GMFunction callback);
    public void __rustore_sdk_pay_cancel(String purchase_id, GMFunction callback);
    public void __rustore_sdk_pay_acknowledge(String purchase_id, boolean acknowledged, String developer_payload, GMFunction callback);
    public void __rustore_sdk_pay_old_subscriptions(GMFunction callback);
    public void __rustore_sdk_review_prepare(GMFunction callback);
    public void __rustore_sdk_review_show(GMFunction callback);
    public void __rustore_sdk_update_check(GMFunction callback);
    public void __rustore_sdk_update_start(int kind, GMFunction callback);
    public void __rustore_sdk_update_install(int kind, GMFunction callback);
    public void __rustore_sdk_update_listen(GMFunction on_event);
    public void __rustore_sdk_config_start(String app_id, String options, GMFunction callback);
    public void __rustore_sdk_config_fetch(String keys, GMFunction callback);
    public void __rustore_sdk_referrer(GMFunction callback);
    public void __rustore_sdk_push_available(GMFunction callback);
    public void __rustore_sdk_push_token(GMFunction callback);
    public void __rustore_sdk_push_delete_token(GMFunction callback);
    public void __rustore_sdk_push_topic(String topic, boolean subscribe, GMFunction callback);
    public void __rustore_sdk_push_listen(GMFunction on_event);
}