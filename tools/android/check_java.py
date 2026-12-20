"""Compiles the extension's Java against RuStore's real libraries, without GameMaker or Gradle (seconds, not minutes):
    python tools/android/check_java.py <folder> [android.jar] [jdk]
<folder> holds the unpacked .aar files of https://nexus-external.rustore.ru/repository/maven-rustore-exposed (one folder
each, with its classes.jar) and kotlin-stdlib.jar."""
import glob, os, subprocess, sys, tempfile
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
libs = sys.argv[1]
android = sys.argv[2] if len(sys.argv) > 2 else "D:/Android/sdk/platforms/android-36/android.jar"
jdk = sys.argv[3] if len(sys.argv) > 3 else "D:/Android/jdk17"
P = "com.kaguva.check"
STUBS = {  # what GameMaker's own Java gives an extension
    "RunnerActivity": f"package {P}; public class RunnerActivity extends android.app.Activity {{ public static RunnerActivity CurrentActivity; }}",
    "RunnerSocial": f"package {P}; public class RunnerSocial {{ public void onNewIntent(android.content.Intent i) {{}} public void onResume() {{}} }}",
    "RunnerJNILib": "package com.yoyogames.runner; public class RunnerJNILib { public static String extOptGetString(String a, String b) { return null; } public static String extGetVersion(String a) { return null; } }",
}
with tempfile.TemporaryDirectory() as w:
    files = []
    for f in glob.glob(os.path.join(ROOT, "source", "GMRuStore_gml", "extensions", "*", "AndroidSource", "Java", "**", "*.java"), recursive=True):
        STUBS[os.path.basename(f)[:-5]] = open(f, encoding="utf-8").read().replace("${YYAndroidPackageName}", P)
    for name, text in STUBS.items():
        d = os.path.join(w, name)
        os.makedirs(d)
        files.append(os.path.join(d, name + ".java"))
        open(files[-1], "w", encoding="utf-8").write(text)
    cp = [android] + glob.glob(libs + "/**/classes.jar", recursive=True) + glob.glob(libs + "/**/kotlin-stdlib*.jar", recursive=True)
    r = subprocess.run([os.path.join(jdk, "bin", "javac"), "-nowarn", "-Xmaxerrs", "60", "-source", "17", "-target", "17", "-encoding", "UTF-8", "-proc:none", "-d",
                        os.path.join(w, "out"), "-cp", os.pathsep.join(cp)] + files, capture_output=True, text=True)
    print((r.stdout + r.stderr).replace(w, "")[-9000:])
    print("JAVA OK" if r.returncode == 0 else "JAVA FAILED", len(files), "files")
sys.exit(r.returncode)
