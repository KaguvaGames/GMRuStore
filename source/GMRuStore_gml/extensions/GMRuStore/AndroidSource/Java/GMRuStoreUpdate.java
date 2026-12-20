package ${YYAndroidPackageName};

import static ${YYAndroidPackageName}.GMRuStoreCommon.*;

import ${YYAndroidPackageName}.GMExtWire.GMFunction;

import android.app.Activity;
import android.content.Context;
import android.util.Log;

import org.json.JSONObject;

import ru.rustore.sdk.appupdate.errors.RuStoreInstallException;
import ru.rustore.sdk.appupdate.listener.InstallStateUpdateListener;
import ru.rustore.sdk.appupdate.manager.RuStoreAppUpdateManager;
import ru.rustore.sdk.appupdate.manager.factory.RuStoreAppUpdateManagerFactory;
import ru.rustore.sdk.appupdate.model.AppUpdateInfo;
import ru.rustore.sdk.appupdate.model.AppUpdateOptions;

// Updates of the game: ru.rustore.sdk:appupdate. An AppUpdateInfo can be used once: each start asks for a new one.
final class GMRuStoreUpdate {

    private static final int IMMEDIATE = 1, SILENT = 2;     // AppUpdateType
    private static final int AVAILABLE = 2, IN_PROGRESS = 3; // UpdateAvailability
    private static final int ERROR_ABORTED = 4010;           // the player said no

    private static RuStoreAppUpdateManager manager;
    private static InstallStateUpdateListener listener;
    private static volatile GMFunction onEvent;

    private GMRuStoreUpdate() { }

    private static RuStoreAppUpdateManager manager(Context c) {
        if (manager == null) manager = RuStoreAppUpdateManagerFactory.INSTANCE.create(c.getApplicationContext());
        return manager;
    }

    private static boolean error(Throwable e, Answer answer) {
        if (!(e instanceof RuStoreInstallException)) return false;
        int number = ((RuStoreInstallException) e).getCode();
        answer.give(number == ERROR_ABORTED ? CANCELLED : INSTALL_FAILED, String.valueOf(number), message(e), null);
        return true;
    }

    private static AppUpdateOptions options(int kind) { return new AppUpdateOptions.Builder().appUpdateType(kind).build(); }

    static void check(GMFunction callback) {
        onMainThread(callback, GMRuStoreUpdate::error, (activity, answer) ->
            finish(manager(activity).getAppUpdateInfo(), answer, GMRuStoreUpdate::error, i -> {
                JSONObject o = new JSONObject();
                put(o, "availability", i.getUpdateAvailability());
                put(o, "status", i.getInstallStatus());
                put(o, "version_name", i.getAvailableVersionName());
                put(o, "version_code", i.getAvailableVersionCode());
                put(o, "file_size", i.getFileSize());
                put(o, "priority", i.getUpdatePriority());
                put(o, "updated_at", i.getUpdatedAt());
                put(o, "whats_new", i.getWhatsNew());
                put(o, "immediate_allowed", i.isUpdateTypeAllowed(IMMEDIATE));
                return put(o, "silent_allowed", i.isUpdateTypeAllowed(SILENT));
            }));
    }

    static void start(int kind, GMFunction callback) {
        onMainThread(callback, GMRuStoreUpdate::error, (activity, answer) ->
            manager(activity).getAppUpdateInfo()
                .addOnSuccessListener(i -> {
                    if (i.getUpdateAvailability() == AVAILABLE || i.getUpdateAvailability() == IN_PROGRESS) launch(activity, i, kind, answer);
                    else answer.fail(NOT_READY, "RuStore has no update for this game now");
                })
                .addOnFailureListener(t -> failed(t, GMRuStoreUpdate::error, answer)));
    }

    private static void launch(Activity activity, AppUpdateInfo info, int kind, Answer answer) {
        try {
            manager(activity).startUpdateFlow(info, options(kind))
                .addOnSuccessListener(result -> {
                    int r = result == null ? 2 : result; // 2: no screen could be opened
                    if (r == Activity.RESULT_OK) answer.ok(null);
                    else if (r == Activity.RESULT_CANCELED) answer.give(CANCELLED, "0", "The player did not start the update", null);
                    else answer.give(INSTALL_FAILED, String.valueOf(r), "RuStore's update screen could not be opened", null);
                })
                .addOnFailureListener(t -> failed(t, GMRuStoreUpdate::error, answer));
        } catch (Throwable t) {
            failed(t, GMRuStoreUpdate::error, answer);
        }
    }

    // When this works the game closes; after a flexible update it starts again by itself
    static void install(int kind, GMFunction callback) {
        onMainThread(callback, GMRuStoreUpdate::error, (activity, answer) ->
            finish(manager(activity).completeUpdate(options(kind)), answer, GMRuStoreUpdate::error, null));
    }

    static void listen(GMFunction callback) {
        onEvent = callback;
        final Activity activity = RunnerActivity.CurrentActivity;
        if (activity == null) return;
        activity.runOnUiThread(() -> {
            if (listener != null) return;
            listener = state -> {
                GMFunction f = onEvent;
                if (f == null) return;
                JSONObject o = new JSONObject();
                put(o, "status", state.getInstallStatus());
                put(o, "bytes", state.getBytesDownloaded());
                put(o, "total_bytes", state.getTotalBytesToDownload());
                f.call(put(o, "install_error", state.getInstallErrorCode()).toString());
            };
            try {
                manager(activity).registerListener(listener);
            } catch (Throwable t) {
                Log.w(TAG, "No messages about updates: " + t);
                listener = null;
            }
        });
    }
}
