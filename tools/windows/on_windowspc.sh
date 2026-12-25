#!/bin/bash
# From the laptop: copies the project to the Windows PC, compiles it there with Igor, runs the self-test in its desktop
# session and brings back the logs, the pictures and the HTML5 export (then: tools/web/remote_run.sh).
#     bash tools/windows/on_windowspc.sh [output folder]
WORK="${GM_WIN_WORK:-C:\\gmwork}"; WORK_FWD="${WORK//\\//}"   # work folder on the Windows PC (C:\gmwork unless GM_WIN_WORK is set)
cd "$(dirname "$0")/../.." || exit 1
OUT="${1:-_work/windows}"; mkdir -p "$OUT"
W="$WORK\\rustore"
ssh windowspc "(if exist $W\\GMRuStore rmdir /s /q $W\\GMRuStore) & mkdir $W\\GMRuStore" >/dev/null 2>&1
tar cf - source/GMRuStore_gml tools/windows | ssh windowspc "cd /d $W\\GMRuStore && tar xmf -"
ssh windowspc "powershell -NoProfile -ExecutionPolicy Bypass -File $W\\GMRuStore\\tools\\windows\\rustore_task.ps1 -Root $W\\GMRuStore -Work $W\\work" > "$OUT/windows.txt"
grep -vE "^PASS" "$OUT/windows.txt" | head -70
scp -q "windowspc:$WORK_FWD/rustore/work/out/*" "$OUT/" 2>/dev/null
ssh windowspc "rmdir /s /q $W\\GMRuStore & rmdir /s /q $W\\work" >/dev/null 2>&1
ls "$OUT"
