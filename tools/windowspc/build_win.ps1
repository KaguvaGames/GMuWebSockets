# Builds GMuWebSockets.dll on the Windows PC (run over SSH). Full log: %TEMP%\gmuwebsockets\build.log
$ErrorActionPreference = 'Continue'
$work = "$env:TEMP\gmuwebsockets"; New-Item -ItemType Directory -Force $work | Out-Null
$env:PATH = "C:\SDKs\tools\cmake-4.5.1-windows-x86_64\bin;C:\SDKs\tools\ninja;$env:PATH"
Set-Location "$PSScriptRoot\..\..\source\uWebSockets_gml\extensions\GMuWebSockets\source"
cmake --preset win-x64-release *> "$work\cfg.log"
cmake --build --preset win-x64-release *> "$work\build.log"
"exit: $LASTEXITCODE"
Select-String -Path "$work\build.log" -Pattern ': error |: warning |error LNK|FAILED' | ForEach-Object { $_.Line } | Select-Object -Unique -First 40
Get-ChildItem ..\*.dll | Select-Object Name, Length, LastWriteTime
