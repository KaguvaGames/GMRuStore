# On the Windows PC, in the desktop session (see rustore_task.ps1): compiles the demo with Igor and runs its self-test.
# Twice: with the configuration Autotest (the pretend store may run) and with Default (it must refuse). Then it makes the
# HTML5 export of Autotest (-Web), which remote_run.sh tests.
param([string]$Root = (Resolve-Path "$PSScriptRoot\..\..").Path, [string]$Work = "$(if ($env:GM_WIN_WORK) { $env:GM_WIN_WORK } else { 'C:\gmwork' })\rustore\work", [switch]$Web)
$ErrorActionPreference = 'Continue'
$proj = "$Root\source\GMRuStore_gml\GMRuStore.yyp"
$out = "$Work\out"
New-Item -ItemType Directory -Force $Work, $out | Out-Null
Get-ChildItem $out -File | Remove-Item -Force
$rt = 'C:\ProgramData\GameMakerStudio2\Cache\runtimes\runtime-2024.14.4.268'
$igor = Join-Path $rt 'bin\igor\windows\x64\Igor.exe'
$runner = Join-Path $rt 'windows\x64\Runner.exe'
$uf = Get-ChildItem "$env:APPDATA\GameMakerStudio2" -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'licence.plist') } | Select-Object -First 1
$save = Join-Path $env:LOCALAPPDATA 'GMRuStore'

function Invoke-Igor([string]$Config, [string]$Of, [string]$Zip, [string]$Log, [string[]]$What) {
    # a stale Igor cache runs old GML: always start clean
    Remove-Item -Recurse -Force "$Work\cache", "$Work\temp", $Zip -ErrorAction SilentlyContinue
    Push-Location $Work
    & $igor -j=4 "--project=$proj" "--rp=$rt" "--uf=$($uf.FullName)" "--cache=$Work\cache" "--temp=$Work\temp" "--of=$Of" "--tf=$Zip" "--config=$Config" -r=VM -- @What *> $Log
    Pop-Location
    if (Test-Path $Zip) { "$Config $($What[0]): build ok"; return }
    "$Config $($What[0]): COMPILE FAILED"
    Select-String -Path $Log -Pattern 'error' | ForEach-Object { $_.Line } | Select-Object -Unique -First 40
    Get-Content $Log -Tail 15
}

foreach ($config in 'Autotest', 'Default') {
    $bin = "$Work\bin_$config"; $zip = "$Work\$config.zip"
    Remove-Item -Recurse -Force $bin -ErrorAction SilentlyContinue
    New-Item -ItemType Directory -Force $bin | Out-Null
    Invoke-Igor $config "$bin\game.win" $zip "$out\igor_$config.log" @('windows', 'PackageZip')
    if (-not (Test-Path $zip)) { exit 1 }
    Expand-Archive $zip -DestinationPath $bin -Force
    Get-ChildItem $save -Filter 'gmrustore_autotest_*' -ErrorAction SilentlyContinue | Remove-Item -Force
    $env:GMRUSTORE_AUTOTEST = '1'
    $p = Start-Process -FilePath $runner -ArgumentList "-game `"$bin\data.win`" -debugoutput `"$out\runner_$config.log`"" -WorkingDirectory $bin -PassThru
    if (-not $p.WaitForExit(240000)) { $p.Kill(); 'TIMEOUT' }
    "exit code: $($p.ExitCode)"
    Get-ChildItem $save -Filter 'gmrustore_autotest_*' -ErrorAction SilentlyContinue | ForEach-Object { Copy-Item $_.FullName "$out\$($config)_$($_.Name)" }
    if (Test-Path "$out\$($config)_gmrustore_autotest_log.txt") { Get-Content "$out\$($config)_gmrustore_autotest_log.txt" } else { 'NO LOG' }
    Select-String -Path "$out\runner_$config.log" -Pattern 'ERROR|exception' | ForEach-Object { $_.Line } | Select-Object -First 20
}
if ($Web) { # a folder of its own: Igor zips everything that lies beside the zip
    Remove-Item -Recurse -Force "$Work\web" -ErrorAction SilentlyContinue
    New-Item -ItemType Directory -Force "$Work\web" | Out-Null
    Invoke-Igor 'Autotest' "$Work\web\web.zip" "$Work\web\web.zip" "$out\igor_web.log" @('HTML5', 'zip')
    Copy-Item "$Work\web\web.zip" $out
}
