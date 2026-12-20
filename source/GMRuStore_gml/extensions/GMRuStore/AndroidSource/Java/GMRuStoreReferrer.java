package ${YYAndroidPackageName};

import static ${YYAndroidPackageName}.GMRuStoreCommon.*;

import ${YYAndroidPackageName}.GMExtWire.GMFunction;

import org.json.JSONObject;

import ru.rustore.sdk.install.referrer.InstallReferrerClient;

// Install referrer: ru.rustore.sdk:installreferrer. Its functions that send phone numbers and events to VK's adverts are
// left out on purpose.
final class GMRuStoreReferrer {

    private GMRuStoreReferrer() { }

    static void get(GMFunction callback) {
        onMainThread(callback, null, (activity, answer) ->
            finish(new InstallReferrerClient(activity.getApplicationContext()).getInstallReferrerV2(), answer, null, r -> {
                JSONObject o = new JSONObject();
                if (r == null) return put(o, "found", false); // installed without such a link, or more than 90 days ago
                put(o, "found", true);
                put(o, "referrer", r.getInstallReferrer());
                put(o, "click_time", r.getReferrerClickTimestampSeconds());
                put(o, "install_time", r.getInstallBeginTimestampSeconds());
                put(o, "click_time_server", r.getReferrerClickTimestampServerSeconds());
                put(o, "install_time_server", r.getInstallBeginTimestampServerSeconds());
                return put(o, "from_rustore", r.isFromRuStore());
            }));
    }
}
