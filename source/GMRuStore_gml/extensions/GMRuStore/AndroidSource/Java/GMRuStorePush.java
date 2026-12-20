package ${YYAndroidPackageName};

import static ${YYAndroidPackageName}.GMRuStoreCommon.*;

import ${YYAndroidPackageName}.GMExtWire.GMFunction;

import org.json.JSONObject;

import java.util.ArrayList;

import ru.rustore.sdk.core.feature.model.FeatureAvailabilityResult;
import ru.rustore.sdk.pushclient.RuStorePushClient;
import ru.rustore.sdk.pushclient.messaging.exception.RuStorePushClientException;

// Push messages: ru.rustore.sdk:pushclient. The SDK starts by itself, from the project ID in the manifest.
final class GMRuStorePush {

    private static GMFunction onEvent;
    private static final ArrayList<String> waiting = new ArrayList<>(); // came before the game listens
    private static final int MAX_WAITING = 64;

    private GMRuStorePush() { }

    static int code(Throwable e) {
        if (e instanceof RuStorePushClientException.HostAppNotInstalledException) return STORE_NOT_INSTALLED;
        if (e instanceof RuStorePushClientException.UnauthorizedException) return NOT_LOGGED_IN;
        if (e instanceof RuStorePushClientException.HostAppBackgroundWorkPermissionNotGranted) return STORE_UNAVAILABLE;
        // no app on this phone can carry the messages (by its name: never seen in our tests)
        if (e.getClass().getSimpleName().equals("NoHostsToBindException")) return STORE_NOT_INSTALLED;
        return SDK_ERROR;
    }

    private static boolean error(Throwable e, Answer answer) {
        int code = code(e);
        if (code == SDK_ERROR) return false;
        answer.give(code, e.getClass().getSimpleName(), message(e), null);
        return true;
    }

    private static boolean ready(Answer answer) {
        if (RuStorePushClient.INSTANCE.isInitialized()) return true;
        answer.fail(MISCONFIGURED, "The push SDK did not start: is the option PushProjectId right?");
        return false;
    }

    // Called from the service, on any thread
    static synchronized void emit(JSONObject event) {
        if (onEvent != null) { onEvent.call(event.toString()); return; }
        if (waiting.size() >= MAX_WAITING) waiting.remove(0);
        waiting.add(event.toString());
    }

    static synchronized void listen(GMFunction callback) {
        onEvent = callback;
        if (callback == null) return;
        for (String s : waiting) callback.call(s);
        waiting.clear();
    }

    static void available(GMFunction callback) {
        onMainThread(callback, GMRuStorePush::error, (activity, answer) -> {
            if (ready(answer)) finish(RuStorePushClient.INSTANCE.checkPushAvailability(), answer, GMRuStorePush::error, r -> {
                if (r instanceof FeatureAvailabilityResult.Unavailable)
                    failed(((FeatureAvailabilityResult.Unavailable) r).getCause(), GMRuStorePush::error, answer);
                return null; // after an error the answer is given already: this one is ignored
            });
        });
    }

    static void token(GMFunction callback) {
        onMainThread(callback, GMRuStorePush::error, (activity, answer) -> {
            if (ready(answer)) finish(RuStorePushClient.INSTANCE.getToken(), answer, GMRuStorePush::error, t -> put(new JSONObject(), "token", t));
        });
    }

    static void deleteToken(GMFunction callback) {
        onMainThread(callback, GMRuStorePush::error, (activity, answer) -> {
            if (ready(answer)) finish(RuStorePushClient.INSTANCE.deleteToken(), answer, GMRuStorePush::error, null);
        });
    }

    static void topic(String topic, boolean subscribe, GMFunction callback) {
        onMainThread(callback, GMRuStorePush::error, (activity, answer) -> {
            if (ready(answer)) finish(subscribe ? RuStorePushClient.INSTANCE.subscribeToTopic(topic) : RuStorePushClient.INSTANCE.unsubscribeFromTopic(topic),
                answer, GMRuStorePush::error, null);
        });
    }
}
