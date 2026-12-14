# Runs uws_run.ps1 as a one-time task (gmx_uws) in the logged-in desktop session and prints its transcript
$base = 'C:\gmx\uws'
$log = "$base\task.log"; $done = "$base\task.done"; $cmd = "$base\task.cmd"; $wrap = "$base\task_wrap.ps1"
Remove-Item $log, $done -ErrorAction SilentlyContinue
Set-Content -Path $wrap -Encoding ascii -Value "Start-Transcript -Path `"$log`" -Force | Out-Null`r`n& '$base\uws_run.ps1'`r`nStop-Transcript | Out-Null`r`nSet-Content -Path `"$done`" -Value done"
Set-Content -Path $cmd -Encoding ascii -Value "@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"$wrap`""
schtasks /Create /TN gmx_uws /TR "`"$cmd`"" /SC ONCE /ST 00:00 /RU $env:USERNAME /IT /F | Out-Null
schtasks /Run /TN gmx_uws | Out-Null
$t0 = Get-Date
while (-not (Test-Path $done) -and ((Get-Date) - $t0).TotalSeconds -lt 900) { Start-Sleep -Seconds 2 }
schtasks /Delete /TN gmx_uws /F | Out-Null
if (Test-Path $log) { Get-Content $log } else { 'TIMEOUT: no output (is anyone logged on?)' }
