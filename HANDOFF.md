# GMRuStore: for whoever works on it next

## Where things are

| Path | What |
|---|---|
| `source/GMRuStore_gml` | The GameMaker project (2024.14): the extension, its scripts and the demo |
| `…/extensions/GMRuStore/source/spec.gmidl` | The contract of the native layer: private functions `__rustore_sdk_*` |
| `…/extensions/GMRuStore/AndroidSource/Java/*.java` | Written by hand: one class per part. `code_gen/` there is written by extgen. |
| `…/scripts/GMRuStore_functions` | The public functions: argument checks, complete answers, stubs |
| `…/scripts/GMRuStore_pretend` | The pretend store |
| `…/scripts/scr_rustore_tests`, `scr_rustore_demo`, `obj_rustore_demo` | Self-test and demo |
| `tools/make_ext_yy.py` | Writes `GMRuStore.yy`: options, Gradle, manifest, keep rules, **the SDK versions** |
| `tools/gen_demo_yy.py` | Writes the other `.yy` files and the `.yyp` |

Never edit `GMRuStore.yy`, `code_gen` or `GMRuStore_API` by hand.

## How it works

- **One answer.** `__rustore_begin` makes the callback for every request, real or pretend. Both give
  `(code, sdk_code, message, json)`, so the same reader fills the fields, and the pretend store tests it on every platform.
  In Java `GMRuStoreCommon.Answer` lets only the first answer through.
- **Parts.** Gradle adds each SDK with `implementation` (on) or `compileOnly` (off): the Java of every part always compiles, and
  an off part leaves no library in the game. `GMRuStore.java` looks for each SDK's entry class and touches the part's class only
  when it is there.
- **The payment SDK starts by itself** (a ContentProvider) from two meta-data lines. Its return link is an intent filter on
  GameMaker's activity; `onNewIntent` and the first `onResume` give the link to the SDK.
- **Remote config** has Kotlin value classes in its functions, which Java can't name: `GMRuStoreConfig` calls those by
  reflection. The keep rule for `ru.rustore.sdk.remoteconfig` is there for that. Never look for a Kotlin class by its name there:
  a build with minify on renames it (it broke the first version, and only in such a build).
- **Error names** of the SDKs end up in `sdk_code`: the `keepnames` rules for `Throwable` keep them readable when minify is on.

## Change something

1. After a change of `spec.gmidl`: `bash tools/extgen_on_mac.sh` (extgen runs on a Mac here).
2. New SDK versions: change `PARTS` in `tools/make_ext_yy.py`, run it, then `python tools/android/check_java.py <folder>` compiles the
   Java against the new libraries in seconds. Read RuStore's change list: classes move between versions.
3. `python tools/gen_demo_yy.py` after adding a script.

## Test

- Windows and HTML5: `bash tools/windows/on_windowspc.sh <out>` builds on a Windows PC over SSH and runs the self-test in two
  configurations: `Autotest`, where the pretend store may run, and `Default`, where it must refuse. Then unpack `web.zip` and
  `bash tools/web/remote_run.sh <site> <out>`.
- Android: `python tools/android/variants.py <folder>` makes two projects, one with every part on (and minify on) and one with every
  part off; `tools/android/on_windowspc.sh` builds them; `tools/android/rustore_emu.sh` runs them in an emulator on a Mac.
- If the page stops with "Unexpected token", GameMaker wrote a broken script (once in our five exports): check with
  `node --check html5game/GMRuStore.js` and export again.
- The log ends with `RESULT=PASS` or `RESULT=FAIL`.

## Results

See the table in the [README](README.md).

## To do, by somebody with an account

1. A purchase with RuStore's test mode: one step, two steps, a bank app and back, the game killed while the bank's app is open.
2. The review form, an update and a push message on a phone with the RuStore app.
3. The server example in the guide.
