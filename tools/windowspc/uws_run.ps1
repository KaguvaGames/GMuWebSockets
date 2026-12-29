# GMuWebSockets demo: build with Igor and run the autotest (UWS_AUTOTEST=1). Runs inside the desktop session (uws_task.ps1).
param([string]$Work = "$env:TEMP\gmuwebsockets")
$ErrorActionPreference = 'Continue'
$proj = "$PSScriptRoot\..\..\source\uWebSockets_gml\uWebSockets.yyp"
$out = "$work\out"
New-Item -ItemType Directory -Force $work, $out | Out-Null
Get-ChildItem $out -File | Remove-Item -Force
$rtRoot = 'C:\ProgramData\GameMakerStudio2\Cache\runtimes'
$rt = (Get-ChildItem $rtRoot -Directory -Filter 'runtime-*' | Sort-Object { [version]($_.Name -replace 'runtime-', '') } -Descending | Select-Object -First 1).FullName
$igor = Join-Path $rt 'bin\igor\windows\x64\Igor.exe'
$runner = Join-Path $rt 'windows\x64\Runner.exe'
$uf = Get-ChildItem "$env:APPDATA\GameMakerStudio2" -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'licence.plist') } | Select-Object -First 1
"runtime: $rt"
# a stale Igor cache runs old GML: wipe it every time
Remove-Item -Recurse -Force "$work\cache", "$work\temp", "$work\bin", "$work\game.zip" -ErrorAction SilentlyContinue
$bin = "$work\bin"
New-Item -ItemType Directory -Force $bin | Out-Null
Push-Location $work
& $igor -j=8 "--project=$proj" "--rp=$rt" "--uf=$($uf.FullName)" "--cache=$work\cache" "--temp=$work\temp" "--of=$bin\game.win" "--tf=$work\game.zip" -r=VM -- windows PackageZip *> "$out\igor.log"
Pop-Location
if (-not (Test-Path "$work\game.zip")) { 'COMPILE FAILED'; Select-String -Path "$out\igor.log" -Pattern 'error|Error' | ForEach-Object { $_.Line } | Select-Object -Unique -First 40; Get-Content "$out\igor.log" -Tail 20; exit 1 }
'build ok'
Expand-Archive "$work\game.zip" -DestinationPath $bin -Force
Get-ChildItem $bin -Filter *.dll | ForEach-Object { "  bin: $($_.Name) $($_.Length)" }
$save = Join-Path $env:LOCALAPPDATA 'uWebSockets'
Get-ChildItem $save -Filter 'gmuws_autotest_*' -ErrorAction SilentlyContinue | Remove-Item -Force
$env:UWS_AUTOTEST = '1'
$p = Start-Process -FilePath $runner -ArgumentList "-game `"$bin\data.win`" -debugoutput `"$out\runner.log`"" -WorkingDirectory $bin -PassThru
if (-not $p.WaitForExit(240000)) { $p.Kill(); 'TIMEOUT' }
"exit code: $($p.ExitCode)"
Get-ChildItem $save -Filter 'gmuws_autotest_*' -ErrorAction SilentlyContinue | Copy-Item -Destination $out
if (Test-Path "$out\gmuws_autotest_log.txt") { Get-Content "$out\gmuws_autotest_log.txt" } else { 'NO AUTOTEST LOG' }
Select-String -Path "$out\runner.log" -Pattern 'ERROR|exception|Exception|GMuWebSockets]' | ForEach-Object { $_.Line } | Select-Object -First 30
