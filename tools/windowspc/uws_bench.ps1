# GMuWebSockets demo: build with Igor and run the speed test (UWS_BENCH=1). Runs inside the desktop session: uws_task.ps1 uws_bench.ps1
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
Remove-Item (Join-Path $save 'gmuws_bench*.txt') -ErrorAction SilentlyContinue
# One fresh game per group and server, so a server that stalls can't spoil the next group
foreach ($g in 'a-uws','a-gm','d-uws','d-gm','e-uws','e-gm','b-uws','b-gm','c-uws','c-gm') {
  $env:UWS_BENCH = $g
  $p = Start-Process -FilePath $runner -ArgumentList "-game `"$bin\data.win`" -debugoutput `"$out\runner_$g.log`"" -WorkingDirectory $bin -PassThru
  if (-not $p.WaitForExit(180000)) { $p.Kill(); "$g TIMEOUT" }
  "$g exit code: $($p.ExitCode)"
}
$r = Join-Path $save 'gmuws_bench.txt'
if (Test-Path $r) { Copy-Item $r $out; Get-Content $r } else { 'NO BENCH RESULT' }
Select-String -Path "$out\runner_*.log" -Pattern 'ERROR|exception|Exception|bench\]' | ForEach-Object { $_.Line } | Select-Object -First 60
