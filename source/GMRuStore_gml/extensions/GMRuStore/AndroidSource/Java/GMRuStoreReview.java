package ${YYAndroidPackageName};

import static ${YYAndroidPackageName}.GMRuStoreCommon.*;

import ${YYAndroidPackageName}.GMExtWire.GMFunction;

import android.content.Context;
import android.os.SystemClock;

import ru.rustore.sdk.review.RuStoreReviewManager;
import ru.rustore.sdk.review.RuStoreReviewManagerFactory;
import ru.rustore.sdk.review.errors.RuStoreInvalidReviewInfo;
import ru.rustore.sdk.review.errors.RuStoreRequestLimitReached;
import ru.rustore.sdk.review.errors.RuStoreReviewExists;
import ru.rustore.sdk.review.model.ReviewInfo;

// Reviews: ru.rustore.sdk:review. A prepared form lives about five minutes and is used once.
final class GMRuStoreReview {

    private static RuStoreReviewManager manager;
    private static ReviewInfo prepared; // main thread only
    private static long preparedAt;
    private static final long LIFE_MS = 4 * 60 * 1000;

    private GMRuStoreReview() { }

    private static RuStoreReviewManager manager(Context c) {
        if (manager == null) manager = RuStoreReviewManagerFactory.INSTANCE.create(c.getApplicationContext());
        return manager;
    }

    private static boolean error(Throwable e, Answer answer) {
        int code;
        if (e instanceof RuStoreReviewExists) code = ALREADY_REVIEWED;
        else if (e instanceof RuStoreRequestLimitReached) code = REQUEST_LIMIT;
        else if (e instanceof RuStoreInvalidReviewInfo) code = NOT_READY;
        else return false;
        answer.give(code, e.getClass().getSimpleName(), message(e), null);
        return true;
    }

    static void prepare(GMFunction callback) {
        onMainThread(callback, GMRuStoreReview::error, (activity, answer) ->
            finish(manager(activity).requestReviewFlow(), answer, GMRuStoreReview::error, info -> {
                prepared = info;
                preparedAt = SystemClock.elapsedRealtime();
                return null;
            }));
    }

    static void show(GMFunction callback) {
        onMainThread(callback, GMRuStoreReview::error, (activity, answer) -> {
            ReviewInfo info = prepared;
            prepared = null;
            if (info != null && SystemClock.elapsedRealtime() - preparedAt < LIFE_MS) { launch(activity, info, answer); return; }
            manager(activity).requestReviewFlow()
                .addOnSuccessListener(fresh -> launch(activity, fresh, answer))
                .addOnFailureListener(t -> failed(t, GMRuStoreReview::error, answer));
        });
    }

    private static void launch(Context c, ReviewInfo info, Answer answer) {
        try {
            finish(manager(c).launchReviewFlow(info), answer, GMRuStoreReview::error, null);
        } catch (Throwable t) {
            failed(t, GMRuStoreReview::error, answer);
        }
    }
}
