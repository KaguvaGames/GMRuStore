"""Makes copies of the project for the two test APKs:  python tools/android/variants.py <folder>
  all   every part on, with minify and shrink on (so the keep rules are tested too)
  none  every part off: the APK must not hold a single class of RuStore's SDKs but `core`"""
import os, re, shutil, sys
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PARTS = ["Payments", "Reviews", "Updates", "RemoteConfig", "InstallReferrer", "Push"]


def edit(path, changes):
    s = open(path, encoding="utf-8").read()
    for a, b in changes:
        s, n = re.subn(a, b, s)
        assert n == 1, (a, n)
    open(path, "w", encoding="utf-8", newline="").write(s)


for name in ("all", "none"):
    out = os.path.join(sys.argv[1], name)
    shutil.rmtree(out, ignore_errors=True)
    shutil.copytree(os.path.join(ROOT, "source", "GMRuStore_gml"), out)
    value = "True" if name == "all" else "False"
    edit(os.path.join(out, "extensions", "GMRuStore", "GMRuStore.yy"),
         [(r'("%Name": "' + p + r'",\s*"defaultValue": )"\w+"', r'\1"' + value + '"') for p in PARTS]
         + ([(r'("%Name": "PushProjectId",\s*"defaultValue": )""', r'\1"gmrustore-test"')] if name == "all" else []))
    if name == "all":
        edit(os.path.join(out, "options", "android", "options_android.yy"),
             [(r'("option_android_proguard_minifying":)false', r'\1true'), (r'("option_android_proguard_shrinking":)false', r'\1true')])
print("ok")
