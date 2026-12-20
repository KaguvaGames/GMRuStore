"""Writes extensions/GMRuStore/GMRuStore.yy: everything but the function list, which extgen patches in and this script keeps.
Run before the first extgen run and when the options or injections change:  python tools/make_ext_yy.py"""
import json, os, re, uuid
N = "GMRuStore"
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
YY = os.path.join(ROOT, "source", N + "_gml", "extensions", N, N + ".yy")
# https://www.rustore.ru/help/sdk, bom 2026.12.01, read 2026-12-19
CORE = "ru.rustore.sdk:core:10.6.0"
PARTS = [  # option, default, library, display name, text
    ("Payments", "True", "ru.rustore.sdk:pay:11.3.0", "Payments", "Products, purchases and subscriptions (RuStore Pay SDK)."),
    ("Reviews", "True", "ru.rustore.sdk:review:11.0.0", "Reviews", "The form that asks the player for a rating."),
    ("Updates", "True", "ru.rustore.sdk:appupdate:10.6.0", "Updates", "Looks for a newer version of the game, downloads and installs it."),
    ("RemoteConfig", "False", "ru.rustore.sdk:remoteconfig:10.5.3", "Remote config", "Settings that you change in RuStore Console."),
    ("InstallReferrer", "False", "ru.rustore.sdk:installreferrer:10.6.3", "Install referrer", "Which link or advert the install came from."),
    ("Push", "False", "ru.rustore.sdk:pushclient:7.6.1", "Push messages", "Messages from your server. Adds the notification permission."),
]
ANDROID = 8  # nothing goes into a build for another platform

old = {}
if os.path.exists(YY):
    old = json.loads(re.sub(r",(\s*[}\]])", r"\1", open(YY, encoding="utf-8").read()))
funcs = next((f["functions"] for f in old.get("files", []) if f["filename"] == N + ".ext"), [])


def opt(name, kind, default, display, desc=""):
    return {"$GMExtensionOption": "", "%Name": name, "defaultValue": default, "description": desc, "displayName": display,
            "exportToINI": False, "extensionId": None, "guid": str(uuid.uuid5(uuid.NAMESPACE_URL, "gmrustore-option-" + name)),
            "hidden": False, "listItems": [], "name": name, "optType": kind, "resourceType": "GMExtensionOption",
            "resourceVersion": "2.0"}


BOOL, STRING, LABEL = 0, 2, 5
options = [opt("__label_parts", LABEL, "", "PARTS: one that is off adds nothing to the game")]
options += [opt(o, BOOL, d, name, text) for o, d, _, name, text in PARTS]
options += [
    opt("__label_ids", LABEL, "", "FROM RUSTORE CONSOLE"),
    opt("ConsoleAppId", STRING, "", "App ID",
        "The number in the address of your app's page: console.rustore.ru/apps/<this number>/versions. Payments need it."),
    opt("PayScheme", STRING, "", "Return link (scheme)",
        "The link that brings the player back from a bank's app. Letters, digits, '.', '+' and '-'; starts with a letter. "
        "Empty: the package name is used."),
    opt("PushProjectId", STRING, "", "Push project ID", "RuStore Console > your app > Push notifications > Projects."),
]
O = "${YYEXTOPT_GMRuStore_"


def cond(part, text):
    return f"<toExpand condition='{O}{part}}}'>\n{text}\n</toExpand>"


# A part that is off is still needed to compile its Java class: compileOnly keeps it out of the game.
deps = "\n".join(f"add('{O}{o}}}'.trim().equalsIgnoreCase('true') ? 'implementation' : 'compileOnly', '{lib}')" for o, _, lib, _, _ in PARTS)
pay_filter = cond("Payments", """<intent-filter>
<action android:name="android.intent.action.VIEW" />
<category android:name="android.intent.category.DEFAULT" />
<category android:name="android.intent.category.BROWSABLE" />
<data android:scheme="@string/gmrustore_pay_scheme" />
</intent-filter>""")
pay_ids = cond("Payments", """<meta-data android:name="console_app_id_value" android:value="@string/gmrustore_console_app_id" />
<meta-data android:name="sdk_pay_scheme_value" android:value="@string/gmrustore_pay_scheme" />""")
push = cond("Push", """<meta-data android:name="ru.rustore.sdk.pushclient.project_id" android:value="@string/gmrustore_push_project_id" />
<service android:name=".GMRuStorePushService" android:exported="true" tools:ignore="ExportedService">
<intent-filter>
<action android:name="ru.rustore.sdk.pushclient.MESSAGING_EVENT" />
</intent-filter>
</service>""")
android = f"""
<YYAndroidTopLevelGradleAllprojectsRepositories>
maven {{ url 'https://nexus-external.rustore.ru/repository/maven-rustore-exposed' }}
</YYAndroidTopLevelGradleAllprojectsRepositories>

<YYAndroidGradleDependencies>
implementation '{CORE}'
{deps}
</YYAndroidGradleDependencies>

<YYAndroidGradleAndroid>
def gmrustoreScheme = '{O}PayScheme}}'.trim()
if (gmrustoreScheme.isEmpty()) gmrustoreScheme = '${{YYAndroidPackageName}}'.replace('_', '-')
defaultConfig {{
resValue 'string', 'gmrustore_console_app_id', '{O}ConsoleAppId}}'.trim()
resValue 'string', 'gmrustore_pay_scheme', gmrustoreScheme.toLowerCase(Locale.ROOT)
resValue 'string', 'gmrustore_push_project_id', '{O}PushProjectId}}'.trim()
}}
</YYAndroidGradleAndroid>

<YYAndroidManifestActivityInject>
{pay_filter}
</YYAndroidManifestActivityInject>

<YYAndroidManifestApplicationInject>
{pay_ids}
{push}
</YYAndroidManifestApplicationInject>

<YYAndroidProguard>
-dontwarn ru.rustore.sdk.**
-dontwarn com.vk.push.**
-dontwarn ru.ok.tracer.**
-keepnames class ru.rustore.sdk.pay.RuStorePayClient
-keepnames class ru.rustore.sdk.review.RuStoreReviewManagerFactory
-keepnames class ru.rustore.sdk.appupdate.manager.factory.RuStoreAppUpdateManagerFactory
-keepnames class ru.rustore.sdk.install.referrer.InstallReferrerClient
-keepnames class ru.rustore.sdk.pushclient.RuStorePushClient
-keepnames class ru.rustore.** extends java.lang.Throwable
-keepnames class com.vk.push.** extends java.lang.Throwable
-keep class ru.rustore.sdk.remoteconfig.* {{ *; }}
</YYAndroidProguard>
"""

d = {
    "$GMExtension": "", "%Name": N, "androidactivityinject": None, "androidclassname": N,
    "androidcodeinjection": android.replace("\n", "\r\n"), "androidinject": None, "androidmanifestinject": None,
    "androidPermissions": ["android.permission.INTERNET", "android.permission.ACCESS_NETWORK_STATE"], "androidProps": True,
    "androidsourcedir": "", "author": "Kaguva Games", "classname": "", "copyToTargets": ANDROID,
    "description": "Payments, reviews, updates and more for games in the RuStore app store (Android). Not made by RuStore.",
    "exportToGame": True, "extensionVersion": "1.0.0",
    "files": [{"$GMExtensionFile": "v1", "%Name": "", "constants": [], "copyToTargets": ANDROID, "filename": N + ".ext", "final": "",
               "functions": funcs, "init": "", "kind": 4, "name": "", "origname": "", "ProxyFiles": [],
               "resourceType": "GMExtensionFile", "resourceVersion": "2.0", "uncompress": False, "usesRunnerInterface": False}],
    "gradleinject": None, "hasConvertedCodeInjection": True, "helpfile": "", "HTML5CodeInjection": "", "html5Props": False,
    "IncludedResources": [], "installdir": "", "iosCocoaPodDependencies": "", "iosCocoaPods": "",
    "ioscodeinjection": "", "iosdelegatename": "", "iosplistinject": "", "iosProps": False,
    "iosSystemFrameworkEntries": [], "iosThirdPartyFrameworkEntries": [],
    "license": "", "maccompilerflags": "", "maclinkerflags": "", "macsourcedir": "", "name": N, "options": options,
    "optionsFile": "options.json", "packageId": "", "parent": {"name": N, "path": "folders/" + N + ".yy"}, "productId": "",
    "resourceType": "GMExtension", "resourceVersion": "2.0", "sourcedir": "", "supportedTargets": -1, "tvosclassname": None,
    "tvosCocoaPodDependencies": "", "tvosCocoaPods": "", "tvoscodeinjection": "", "tvosdelegatename": None,
    "tvosmaccompilerflags": "", "tvosmaclinkerflags": "", "tvosplistinject": None, "tvosProps": False,
    "tvosSystemFrameworkEntries": [], "tvosThirdPartyFrameworkEntries": [],
}
with open(YY, "w", encoding="utf-8", newline="\n") as f:
    json.dump(d, f, indent=2)
    f.write("\n")
print("wrote", os.path.relpath(YY, ROOT), len(funcs), "functions")
