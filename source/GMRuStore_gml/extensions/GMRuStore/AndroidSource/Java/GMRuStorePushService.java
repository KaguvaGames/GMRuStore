package ${YYAndroidPackageName};

import static ${YYAndroidPackageName}.GMRuStoreCommon.*;

import org.json.JSONObject;

import java.util.List;
import java.util.Map;

import ru.rustore.sdk.pushclient.messaging.exception.RuStorePushClientException;
import ru.rustore.sdk.pushclient.messaging.model.Notification;
import ru.rustore.sdk.pushclient.messaging.model.RemoteMessage;
import ru.rustore.sdk.pushclient.messaging.service.RuStoreMessagingService;

// In the manifest only when the option Push is on. Android starts it without the game too: then the events wait in
// GMRuStorePush for as long as the process lives.
public class GMRuStorePushService extends RuStoreMessagingService {

    private static JSONObject event(String kind) { return put(new JSONObject(), "kind", kind); }

    @Override
    public void onNewToken(String token) { GMRuStorePush.emit(put(event("token"), "token", token)); }

    @Override
    public void onDeletedMessages() { GMRuStorePush.emit(event("deleted")); }

    @Override
    public void onError(List<? extends RuStorePushClientException> errors) {
        for (RuStorePushClientException e : errors)
            GMRuStorePush.emit(put(put(put(event("error"), "code", GMRuStorePush.code(e)), "sdk_code", e.getClass().getSimpleName()), "message", message(e)));
    }

    @Override
    public void onMessageReceived(RemoteMessage m) {
        JSONObject o = event("message");
        put(o, "message_id", m.getMessageId());
        put(o, "from", m.getFrom());
        JSONObject data = new JSONObject();
        if (m.getData() != null) for (Map.Entry<String, String> e : m.getData().entrySet()) put(data, e.getKey(), e.getValue());
        put(o, "data", data);
        Notification n = m.getNotification();
        put(o, "shown", n != null); // the SDK shows the messages that have a notification part
        if (n != null) {
            put(o, "title", n.getTitle());
            put(o, "body", n.getBody());
            put(o, "image_url", n.getImageUrl() == null ? null : n.getImageUrl().toString());
            put(o, "click_action", n.getClickAction());
        }
        GMRuStorePush.emit(o);
    }
}
