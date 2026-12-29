# Runs uws_run.ps1 (or the script named, e.g. uws_bench.ps1) as a one-time task (gmx_uws) in the logged-in desktop
# session and prints its transcript
param([string]$Script = 'uws_run.ps1', [string]$Work = "$env:TEMP\gmuwebsockets")
$base = $Work; New-Item -ItemType Directory -Force $base | Out-Null
$log = "$base\task.log"; $done = "$base\task.done"; $cmd = "$base\task.cmd"; $wrap = "$base\task_wrap.ps1"
Remove-Item $log, $done -ErrorAction SilentlyContinue
Set-Content -Path $wrap -Encoding ascii -Value "Start-Transcript -Path `"$log`" -Force | Out-Null`r`n& '$PSScriptRoot\$Script' -Work '$Work'`r`nStop-Transcript | Out-Null`r`nSet-Content -Path `"$done`" -Value done"
Set-Content -Path $cmd -Encoding ascii -Value "@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"$wrap`""
schtasks /Create /TN gmx_uws /TR "`"$cmd`"" /SC ONCE /ST 00:00 /RU $env:USERNAME /IT /F | Out-Null
schtasks /Run /TN gmx_uws | Out-Null
$t0 = Get-Date
while (-not (Test-Path $done) -and ((Get-Date) - $t0).TotalSeconds -lt 1500) { Start-Sleep -Seconds 2 }
schtasks /Delete /TN gmx_uws /F | Out-Null
if (Test-Path $log) { Get-Content $log } else { 'TIMEOUT: no output (is anyone logged on?)' }
