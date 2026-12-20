"""Writes the .yy files of the scripts and the demo, and GMRuStore.yyp, by hand (never gm-cli resourcetool):
    python tools/gen_demo_yy.py"""
import os, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
G = os.path.join(ROOT, 'source', 'GMRuStore_gml')
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from demo_templates import *

EV = {"Create_0": (0, 0), "Step_0": (0, 3), "Draw_64": (64, 8)}
O, R = 'obj_rustore_demo', 'rm_rustore_demo'
d = os.path.join(G, 'objects', O)
write(os.path.join(d, O + '.yy'), object_yy(O, [EV[f[:-4]] for f in sorted(os.listdir(d)) if f.endswith('.gml')], None))
LIB = ["GMRuStore_functions", "GMRuStore_pretend"]  # "GMRuStore" is the name of the extension
DEMO = ["scr_rustore_demo", "scr_rustore_tests"]
for s in LIB:
    write(os.path.join(G, 'scripts', s, s + '.yy'), script_yy(s).replace('{"name":"Scripts","path":"folders/Demo/Scripts.yy",}', '{"name":"GMRuStore","path":"folders/GMRuStore.yy",}'))
for s in DEMO:
    write(os.path.join(G, 'scripts', s, s + '.yy'), script_yy(s))
write(os.path.join(G, 'rooms', R, R + '.yy'), room_yy(R, [O]))
res = [("ExtensionCore", "extensions/ExtensionCore/ExtensionCore.yy"), ("GMRuStore", "extensions/GMRuStore/GMRuStore.yy")]
res += [(s, f"scripts/{s}/{s}.yy") for s in ["ExtensionCore_api", "ExtensionCore_exports", "GMRuStore_API"] + LIB + DEMO]
res += [(O, f"objects/{O}/{O}.yy"), (R, f"rooms/{R}/{R}.yy")]
write(os.path.join(G, 'GMRuStore.yyp'), project_yy('GMRuStore', res, [R]))
print('ok', len(res), 'resources')
