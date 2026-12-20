package ${YYAndroidPackageName};

import static ${YYAndroidPackageName}.GMRuStoreCommon.*;

import ${YYAndroidPackageName}.GMExtWire.GMFunction;

import org.json.JSONArray;
import org.json.JSONObject;

import java.lang.reflect.Constructor;
import java.lang.reflect.Method;

import ru.rustore.sdk.remoteconfig.ConfigRequestParameter;
import ru.rustore.sdk.remoteconfig.Environment;
import ru.rustore.sdk.remoteconfig.RemoteConfigClient;
import ru.rustore.sdk.remoteconfig.RemoteConfigClientBuilder;
import ru.rustore.sdk.remoteconfig.RemoteConfigException;
import ru.rustore.sdk.remoteconfig.UpdateBehaviour;

// Remote config: ru.rustore.sdk:remoteconfig. It always asks the server (UpdateBehaviour.Actual): the other ways start an
// Android job that wants the SDK ready before the game's activity exists, which an extension can't promise.
// Some of its functions take Kotlin value classes, which Java can't name: those are called by reflection.
final class GMRuStoreConfig {

    private static RemoteConfigClient client; // main thread only

    private GMRuStoreConfig() { }

    private static boolean error(Throwable e, Answer answer) {
        if (!(e instanceof RemoteConfigException)) return false;
        boolean network = e instanceof RemoteConfigException.RemoteConfigNetworkException
            || e instanceof RemoteConfigException.FailedToReceiveRemoteConfig;
        answer.give(network ? NETWORK : SDK_ERROR, e.getClass().getSimpleName(), message(e), null);
        return true;
    }

    // Kotlin's public constructor for value classes: (a, b, DefaultConstructorMarker). Found by its length: a shrunk
    // build gives the marker class another name.
    private static Object create(Class<?> c, Object a, Object b) throws Exception {
        for (Constructor<?> k : c.getConstructors()) {
            Class<?>[] types = k.getParameterTypes();
            if (types.length == 3 && types[0] == String.class) return k.newInstance(a, b, null);
        }
        throw new NoSuchMethodException(c.getName());
    }

    // Kotlin adds a hyphen and a code to such names: setAppVersion-nqGfzuc
    private static void set(RemoteConfigClientBuilder b, String name, String value) throws Exception {
        if (value == null) return;
        for (Method m : RemoteConfigClientBuilder.class.getMethods())
            if (m.getName().startsWith(name + "-") && m.getParameterTypes().length == 1) { m.invoke(b, value); return; }
        throw new NoSuchMethodException(name);
    }

    static void start(String appId, String options, GMFunction callback) {
        onMainThread(callback, GMRuStoreConfig::error, (activity, answer) -> {
            if (client != null) { answer.fail(NOT_READY, "Remote config runs already: its options can't change until the game starts again"); return; }
            JSONObject o = new JSONObject(options);
            RemoteConfigClientBuilder b = (RemoteConfigClientBuilder) create(RemoteConfigClientBuilder.class, appId, activity.getApplicationContext());
            set(b, "setOsVersion", optional(o, "os_version"));
            set(b, "setAppVersion", optional(o, "app_version"));
            set(b, "setAppBuild", optional(o, "app_build"));
            set(b, "setDeviceId", optional(o, "device_id"));
            set(b, "setDevice", optional(o, "device_model"));
            String environment = optional(o, "environment");
            if (environment != null) for (Environment e : Environment.class.getEnumConstants())
                if (e.name().equalsIgnoreCase(environment)) b.setEnvironment(e);
            String account = optional(o, "account"), language = optional(o, "language");
            if (account != null || language != null) {
                final ConfigRequestParameter parameter = (ConfigRequestParameter) create(ConfigRequestParameter.class, language, account);
                b.setConfigRequestParameterProvider(() -> parameter);
            }
            b.setUpdateBehaviour(UpdateBehaviour.Actual.INSTANCE);
            client = b.build();
            finish(client.init(), answer, GMRuStoreConfig::error, null);
        });
    }

    static void fetch(String keys, GMFunction callback) {
        onMainThread(callback, GMRuStoreConfig::error, (activity, answer) -> {
            if (client == null) { answer.fail(NOT_READY, "Call rustore_config_start first"); return; }
            final JSONArray names = new JSONArray(keys);
            finish(client.getRemoteConfig(), answer, GMRuStoreConfig::error, config -> {
                JSONArray values = new JSONArray(); // pairs: a key may have any name
                for (int i = 0; i < names.length(); i++) {
                    String k = names.getString(i);
                    if (config.containsKey(k)) values.put(new JSONArray().put(k).put(text(config.getString(k))));
                }
                return put(new JSONObject(), "values", values);
            });
        });
    }
}
