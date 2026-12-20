package ${YYAndroidPackageName};

import static ${YYAndroidPackageName}.GMRuStoreCommon.*;

import ${YYAndroidPackageName}.GMExtWire.GMFunction;

import android.app.Activity;
import android.content.Intent;
import android.os.Build;
import android.util.Log;

import org.json.JSONObject;

import ru.rustore.sdk.core.util.RuStoreUtils;

// GMRuStore on Android: the contract is in source/spec.gmidl. Each SDK has a class of its own, and that class is touched
// only when the SDK is in the build (its option is on): a game carries only what it uses.
public class GMRuStore extends GMRuStoreInternal {

    private static final String[][] PARTS = {
        {"payments", "ru.rustore.sdk.pay.RuStorePayClient"},
        {"reviews", "ru.rustore.sdk.review.RuStoreReviewManagerFactory"},
        {"updates", "ru.rustore.sdk.appupdate.manager.factory.RuStoreAppUpdateManagerFactory"},
        {"remote_config", "ru.rustore.sdk.remoteconfig.RemoteConfigClient"},
        {"install_referrer", "ru.rustore.sdk.install.referrer.InstallReferrerClient"},
        {"push", "ru.rustore.sdk.pushclient.RuStorePushClient"}
    };
    private static final int PAYMENTS = 0, REVIEWS = 1, UPDATES = 2, CONFIG = 3, REFERRER = 4, PUSH = 5;
    private static final boolean[] included = new boolean[PARTS.length];
    static {
        for (int i = 0; i < PARTS.length; i++) {
            try {
                Class.forName(PARTS[i][1], false, GMRuStore.class.getClassLoader());
                included[i] = true;
            } catch (Throwable t) {
                included[i] = false;
            }
        }
    }

    // True when the part is in the build. If not, the callback gets the reason.
    private static boolean has(int part, GMFunction callback) {
        if (included[part]) return true;
        new Answer(callback).fail(NOT_INCLUDED, "The part '" + PARTS[part][0] + "' is not in this build: turn it on in the options of the extension GMRuStore");
        return false;
    }

    // ------------------------------------------------------------------------------------ back from a bank's own app

    private boolean firstIntentRead;

    private static void payLink(Intent intent) {
        Activity activity = RunnerActivity.CurrentActivity;
        if (!included[PAYMENTS] || intent == null || intent.getData() == null || activity == null) return;
        String scheme = intent.getData().getScheme();
        int id = activity.getResources().getIdentifier("gmrustore_pay_scheme", "string", activity.getPackageName());
        if (scheme != null && id != 0 && scheme.equals(activity.getString(id))) GMRuStorePay.link(intent);
    }

    @Override
    public void onNewIntent(Intent intent) { payLink(intent); }

    @Override
    public void onResume() { // Android closed the game while the bank's app was open: the link has started it again
        if (firstIntentRead || RunnerActivity.CurrentActivity == null) return;
        firstIntentRead = true;
        payLink(RunnerActivity.CurrentActivity.getIntent());
    }

    // ------------------------------------------------------------------------------------------------------- the store

    @Override
    public String __rustore_sdk_modules() {
        JSONObject o = new JSONObject();
        for (int i = 0; i < PARTS.length; i++) put(o, PARTS[i][0], included[i]);
        return o.toString();
    }

    @Override
    public boolean __rustore_sdk_store_installed() {
        Activity activity = RunnerActivity.CurrentActivity;
        try {
            return activity != null && RuStoreUtils.INSTANCE.isRuStoreInstalled(activity);
        } catch (Throwable t) {
            return false;
        }
    }

    @SuppressWarnings("deprecation")
    @Override
    public String __rustore_sdk_installer() {
        Activity activity = RunnerActivity.CurrentActivity;
        if (activity == null) return "";
        try {
            return text(Build.VERSION.SDK_INT >= 30
                ? activity.getPackageManager().getInstallSourceInfo(activity.getPackageName()).getInstallingPackageName()
                : activity.getPackageManager().getInstallerPackageName(activity.getPackageName()));
        } catch (Throwable t) {
            return "";
        }
    }

    @Override
    public void __rustore_sdk_open(int target) {
        final Activity activity = RunnerActivity.CurrentActivity;
        if (activity == null) return;
        activity.runOnUiThread(() -> {
            try {
                if (target == 0) RuStoreUtils.INSTANCE.openRuStore(activity);
                else if (target == 1) RuStoreUtils.INSTANCE.openRuStoreAuthorization(activity);
                else RuStoreUtils.INSTANCE.openRuStoreDownloadInstruction(activity);
            } catch (Throwable t) {
                Log.w(TAG, "RuStore could not be opened: " + t);
            }
        });
    }

    // ------------------------------------------------------------------------------------------------------- the parts

    @Override public void __rustore_sdk_pay_available(GMFunction callback) { if (has(PAYMENTS, callback)) GMRuStorePay.available(callback); }
    @Override public void __rustore_sdk_pay_user(GMFunction callback) { if (has(PAYMENTS, callback)) GMRuStorePay.user(callback); }
    @Override public void __rustore_sdk_pay_products(String ids, GMFunction callback) { if (has(PAYMENTS, callback)) GMRuStorePay.products(ids, callback); }
    @Override public void __rustore_sdk_pay_purchase(String params, GMFunction callback, GMFunction on_event) {
        if (has(PAYMENTS, callback)) GMRuStorePay.buy(params, callback, on_event);
    }
    @Override public void __rustore_sdk_pay_purchases(String product_type, String status, String acknowledgement, GMFunction callback) {
        if (has(PAYMENTS, callback)) GMRuStorePay.list(product_type, status, acknowledgement, callback);
    }
    @Override public void __rustore_sdk_pay_purchase_info(String purchase_id, GMFunction callback) { if (has(PAYMENTS, callback)) GMRuStorePay.info(purchase_id, callback); }
    @Override public void __rustore_sdk_pay_confirm(String purchase_id, String developer_payload, GMFunction callback) {
        if (has(PAYMENTS, callback)) GMRuStorePay.confirm(purchase_id, developer_payload, callback);
    }
    @Override public void __rustore_sdk_pay_cancel(String purchase_id, GMFunction callback) { if (has(PAYMENTS, callback)) GMRuStorePay.cancel(purchase_id, callback); }
    @Override public void __rustore_sdk_pay_acknowledge(String purchase_id, boolean acknowledged, String developer_payload, GMFunction callback) {
        if (has(PAYMENTS, callback)) GMRuStorePay.acknowledge(purchase_id, acknowledged, developer_payload, callback);
    }
    @Override public void __rustore_sdk_pay_old_subscriptions(GMFunction callback) { if (has(PAYMENTS, callback)) GMRuStorePay.oldSubscriptions(callback); }

    @Override public void __rustore_sdk_review_prepare(GMFunction callback) { if (has(REVIEWS, callback)) GMRuStoreReview.prepare(callback); }
    @Override public void __rustore_sdk_review_show(GMFunction callback) { if (has(REVIEWS, callback)) GMRuStoreReview.show(callback); }

    @Override public void __rustore_sdk_update_check(GMFunction callback) { if (has(UPDATES, callback)) GMRuStoreUpdate.check(callback); }
    @Override public void __rustore_sdk_update_start(int kind, GMFunction callback) { if (has(UPDATES, callback)) GMRuStoreUpdate.start(kind, callback); }
    @Override public void __rustore_sdk_update_install(int kind, GMFunction callback) { if (has(UPDATES, callback)) GMRuStoreUpdate.install(kind, callback); }
    @Override public void __rustore_sdk_update_listen(GMFunction on_event) { if (included[UPDATES]) GMRuStoreUpdate.listen(on_event); }

    @Override public void __rustore_sdk_config_start(String app_id, String options, GMFunction callback) {
        if (has(CONFIG, callback)) GMRuStoreConfig.start(app_id, options, callback);
    }
    @Override public void __rustore_sdk_config_fetch(String keys, GMFunction callback) { if (has(CONFIG, callback)) GMRuStoreConfig.fetch(keys, callback); }

    @Override public void __rustore_sdk_referrer(GMFunction callback) { if (has(REFERRER, callback)) GMRuStoreReferrer.get(callback); }

    @Override public void __rustore_sdk_push_available(GMFunction callback) { if (has(PUSH, callback)) GMRuStorePush.available(callback); }
    @Override public void __rustore_sdk_push_token(GMFunction callback) { if (has(PUSH, callback)) GMRuStorePush.token(callback); }
    @Override public void __rustore_sdk_push_delete_token(GMFunction callback) { if (has(PUSH, callback)) GMRuStorePush.deleteToken(callback); }
    @Override public void __rustore_sdk_push_topic(String topic, boolean subscribe, GMFunction callback) {
        if (has(PUSH, callback)) GMRuStorePush.topic(topic, subscribe, callback);
    }
    @Override public void __rustore_sdk_push_listen(GMFunction on_event) { if (included[PUSH]) GMRuStorePush.listen(on_event); }
}
