#!/bin/bash
# Runs extgen on the Mac mini (~/tools/extgen) and copies the generated files back:  bash tools/extgen_on_mac.sh
set -e
cd "$(dirname "$0")/.."
E=source/GMRuStore_gml/extensions/GMRuStore; W='~/gmx/gmrustore_gen'
tar cf - --exclude=out source/GMRuStore_gml docs | ssh macmini "rm -rf $W && mkdir -p $W && cd $W && tar xf - 2>/dev/null; cd $W/$E/source && ~/tools/extgen/extgen --config config.json 2>&1 | tail -8"
ssh macmini "cd $W && tar cf - $E/source $E/GMRuStore.yy $E/AndroidSource/Java/code_gen source/GMRuStore_gml/scripts/GMRuStore_API/GMRuStore_API.gml source/GMRuStore_gml/scripts/ExtensionCore_api docs/extgen_docs.js; rm -rf $W" | tar xmf -
perl tools/patch_extcore_web.pl source/GMRuStore_gml/scripts/ExtensionCore_api/ExtensionCore_api.gml
python tools/make_ext_yy.py
