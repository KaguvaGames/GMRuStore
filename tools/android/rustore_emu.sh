#!/bin/bash
# On the Mac mini: runs self-test APKs in the Android emulator (which has no RuStore app) and takes the pictures.
#     bash rustore_emu.sh <output folder> <apk>...
# It closes the emulator and removes the game when it is done.
export ANDROID_HOME=~/Library/Android/sdk; A="$ANDROID_HOME/platform-tools/adb -s emulator-5554"; T="$ANDROID_HOME/build-tools/35.0.0/aapt2"
O="$1"; shift; rm -rf "$O"; mkdir -p "$O"; P=
L=~/emu/.lock; mkdir -p ~/emu   # the same lock as emu_run.sh
for i in $(seq 1 1440); do mkdir $L 2>/dev/null && break; P0=$(cat $L/pid 2>/dev/null); [ -n "$P0" ] && ! kill -0 $P0 2>/dev/null && rm -rf $L; sleep 5; done
[ -d $L ] && [ ! -f $L/pid ] && echo $$ > $L/pid; [ "$(cat $L/pid 2>/dev/null)" = $$ ] || { echo "emulator busy"; exit 9; }
trap '$A uninstall ${P:-none} >/dev/null 2>&1; $A shell sync; sleep 3; $A emu kill >/dev/null 2>&1; rm -rf $L' EXIT
UP=; booted() { $ANDROID_HOME/platform-tools/adb devices | grep -q "emulator-5554.*device" && [ "$($A shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ]; }
booted && UP=1
for i in 1 2; do
    [ -n "$UP" ] && break
    nohup $ANDROID_HOME/emulator/emulator -avd gmphone -no-window -gpu ${EMU_GPU:-host} -no-audio -no-snapshot -no-boot-anim -no-metrics > "$O/emulator.txt" 2>&1 </dev/null &
    for k in $(seq 80); do sleep 3; booted && { UP=1; break; }; done
    [ -n "$UP" ] || { $A emu kill >/dev/null 2>&1; kill $! 2>/dev/null; sleep 8; }
done
[ -n "$UP" ] || { echo "the emulator did not start"; exit 8; }
$A shell "svc wifi enable; svc data enable" >/dev/null 2>&1
for i in $(seq 60); do $A shell ping -c 1 -W 1 api-m.rustore.ru 2>&1 | grep -q "^PING" && break; sleep 1; done # its name is found: the network is up

for APK in "$@"; do
    N=$(basename "$APK" .apk); P=$($T dump packagename "$APK"); ACT=$($T dump badging "$APK" 2>/dev/null | sed -n "s/^launchable-activity: name='\([^']*\)'.*/\1/p" | head -1)
    $T dump xmltree --file AndroidManifest.xml "$APK" > "$O/${N}_manifest.txt" 2>/dev/null; $T dump permissions "$APK" > "$O/${N}_permissions.txt"
    $A uninstall $P >/dev/null 2>&1; $A install -r -g "$APK" 2>&1 | tail -1; $A logcat -c
    $A shell am start -W -n "$P/$ACT" 2>&1 | grep -E "Status|Error"
    E=$(( $(date +%s) + 1200 )); DONE=
    while [ $(date +%s) -lt $E ]; do
        sleep 1; $A logcat -d -s yoyo:V > "$O/$N.log" 2>/dev/null
        for S in $(grep -o "SHOT [0-9a-z_]*" "$O/$N.log" | cut -c6-); do case "$DONE" in *$S*) continue;; esac; DONE="$DONE $S"
            $A exec-out screencap -p > "$O/${N}_$S.png"; done
        grep -q "done RESULT=" "$O/$N.log" && break
        $A shell pidof $P >/dev/null || { echo "app gone"; break; }
    done
    sleep 2; $A exec-out screencap -p > "$O/${N}_end.png"; $A logcat -d > "$O/$N.log"
    echo "== $N"; grep -E "FATAL|AndroidRuntime|UnsatisfiedLink|VerifyError|NoClassDef" "$O/$N.log" | head -12
    grep -E "GMRuStore autotest" "$O/$N.log" | grep -E "FAIL|INFO|\[real\]|checks:|RESULT|start GMRuStore|SHOT" | sed -E 's/^[0-9-]+ [0-9:.]+ +[0-9]+ +[0-9]+ //' | cut -c1-400
    if [ -n "${AFTER:-}" ]; then . "$AFTER"; fi # more steps by hand with the game open
done
