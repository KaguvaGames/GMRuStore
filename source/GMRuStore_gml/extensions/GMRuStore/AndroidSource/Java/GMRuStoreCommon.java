package ${YYAndroidPackageName};

import ${YYAndroidPackageName}.GMExtWire.GMFunction;

import android.app.Activity;
import android.util.Log;

import org.json.JSONException;
import org.json.JSONObject;

import java.util.Date;
import java.util.concurrent.atomic.AtomicBoolean;

import ru.rustore.sdk.core.exception.RuStoreApplicationBannedException;
import ru.rustore.sdk.core.exception.RuStoreConnectionTimeout;
import ru.rustore.sdk.core.exception.RuStoreFeatureUnavailableException;
import ru.rustore.sdk.core.exception.RuStoreNotInstalledException;
import ru.rustore.sdk.core.exception.RuStoreOutdatedException;
import ru.rustore.sdk.core.exception.RuStoreServiceUnavailableException;
import ru.rustore.sdk.core.exception.RuStoreTrustException;
import ru.rustore.sdk.core.exception.RuStoreUserBannedException;
import ru.rustore.sdk.core.exception.RuStoreUserUnauthorizedException;
import ru.rustore.sdk.core.tasks.Task;

// What every part of GMRuStore needs: the error numbers, answers, the main thread and JSON.
// ru.rustore.sdk:core is in every build; the classes of the other SDKs only when their option is on.
final class GMRuStoreCommon {

    static final String TAG = "GMRuStore";

    // RuStoreError of the script GMRuStore_functions
    static final int OK = 0, STORE_NOT_INSTALLED = 1, STORE_OUTDATED = 2, NOT_LOGGED_IN = 3, USER_BANNED = 4,
        GAME_BANNED = 5, CANCELLED = 6, NETWORK = 7, STORE_UNAVAILABLE = 8, PAYMENT_FAILED = 9, MISCONFIGURED = 10,
        REQUEST_LIMIT = 11, ALREADY_REVIEWED = 12, INSTALL_FAILED = 13, ALREADY_OWNED = 14, PRODUCT_NOT_FOUND = 15,
        PURCHASE_NOT_FOUND = 16, UNFINISHED_PURCHASE = 17, WRONG_STATE = 18, SECURITY = 19,
        INVALID_ARGUMENT = -3, NOT_INCLUDED = -4, NO_ACTIVITY = -5, NOT_READY = -7, SDK_ERROR = -100;

    private GMRuStoreCommon() { }

    interface Work { void run(Activity activity, Answer answer) throws Exception; }
    interface Reader<T> { JSONObject read(T value) throws Exception; }
    interface Errors { boolean answer(Throwable error, Answer answer); }

    // One answer for one request, whatever the SDK does
    static final class Answer {
        private final GMFunction callback;
        private final AtomicBoolean given = new AtomicBoolean();
        Answer(GMFunction callback) { this.callback = callback; }

        void give(int code, String sdkCode, String message, JSONObject data) {
            if (callback == null || !given.compareAndSet(false, true)) return;
            callback.call((double) code, text(sdkCode), text(message), data == null ? "" : data.toString());
        }
        void ok(JSONObject data) { give(OK, "", "", data); }
        void fail(int code, String message) { give(code, "", message, null); }

        // The errors of ru.rustore.sdk:core, which all SDKs throw
        void fail(Throwable e) { fail(e, null); }
        void fail(Throwable e, JSONObject data) {
            int code;
            if (e instanceof RuStoreNotInstalledException) code = STORE_NOT_INSTALLED;
            else if (e instanceof RuStoreOutdatedException) code = STORE_OUTDATED;
            else if (e instanceof RuStoreUserUnauthorizedException) code = NOT_LOGGED_IN;
            else if (e instanceof RuStoreUserBannedException) code = USER_BANNED;
            else if (e instanceof RuStoreApplicationBannedException) code = GAME_BANNED;
            else if (e instanceof RuStoreFeatureUnavailableException || e instanceof RuStoreServiceUnavailableException
                || e instanceof RuStoreConnectionTimeout) code = STORE_UNAVAILABLE;
            else if (e instanceof RuStoreTrustException) code = SECURITY;
            else if (e instanceof java.io.IOException) code = NETWORK;
            else code = SDK_ERROR;
            give(code, e.getClass().getSimpleName(), message(e), data);
        }
    }

    static String text(String s) { return s == null ? "" : s; }

    static String message(Throwable e) {
        String m = e.getMessage();
        Throwable cause = e.getCause();
        if (cause != null && cause != e && cause.getMessage() != null && (m == null || !m.contains(cause.getMessage())))
            m = (m == null ? "" : m + ": ") + cause.getMessage();
        return m == null || m.isEmpty() ? e.getClass().getSimpleName() : m;
    }

    // Runs work on Android's main thread. When it can't run, or throws before the SDK took the request, the callback gets
    // the reason.
    static void onMainThread(GMFunction callback, final Errors errors, final Work work) {
        final Answer answer = new Answer(callback);
        Activity first = RunnerActivity.CurrentActivity;
        if (first == null) { answer.fail(NO_ACTIVITY, "The game has no Android activity now"); return; }
        first.runOnUiThread(() -> {
            Activity activity = RunnerActivity.CurrentActivity;
            if (activity == null || activity.isFinishing() || activity.isDestroyed()) {
                answer.fail(NO_ACTIVITY, "The game has no Android activity now");
                return;
            }
            try {
                work.run(activity, answer);
            } catch (Throwable t) {
                failed(t, errors, answer);
            }
        });
    }

    static void failed(Throwable t, Errors errors, Answer answer) {
        Log.w(TAG, "RuStore's SDK answered with an error: " + t);
        if (errors == null || !errors.answer(t, answer)) answer.fail(t);
    }

    // Gives the result of an SDK task to the callback. read == null: a task without a result.
    static <T> void finish(Task<T> task, final Answer answer, final Errors errors, final Reader<T> read) {
        task.addOnSuccessListener(value -> {
            try {
                answer.ok(read == null ? null : read.read(value));
            } catch (Throwable t) {
                failed(t, errors, answer);
            }
        });
        task.addOnFailureListener(t -> failed(t, errors, answer));
    }

    // ---- JSON: a null value leaves the field out; the GML side fills in its default

    static JSONObject put(JSONObject o, String key, Object value) {
        try {
            if (value != null) o.put(key, value);
        } catch (JSONException ignored) { } // only for NaN and infinite numbers
        return o;
    }
    static Long seconds(Date d) { return d == null ? null : d.getTime() / 1000L; }
    static String word(Object anEnum) { return anEnum == null ? null : ((Enum<?>) anEnum).name(); }
    static String optional(JSONObject o, String key) {
        String s = o.optString(key, "");
        return s.isEmpty() ? null : s;
    }
}
