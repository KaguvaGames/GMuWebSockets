# Builds GMuWebSockets.dll on the Windows PC (run over SSH). Repo copy: C:\gmx\uws\GMuWebSockets. Full log: C:\gmx\uws\build.log
$ErrorActionPreference = 'Continue'
$env:PATH = "C:\SDKs\tools\cmake-4.5.1-windows-x86_64\bin;C:\SDKs\tools\ninja;$env:PATH"
Set-Location 'C:\gmx\uws\GMuWebSockets\source\uWebSockets_gml\extensions\GMuWebSockets\source'
cmake --preset win-x64-release *> C:\gmx\uws\cfg.log
cmake --build --preset win-x64-release *> C:\gmx\uws\build.log
"exit: $LASTEXITCODE"
Select-String -Path C:\gmx\uws\build.log -Pattern ': error |: warning |error LNK|FAILED' | ForEach-Object { $_.Line } | Select-Object -Unique -First 40
Get-ChildItem ..\*.dll | Select-Object Name, Length, LastWriteTime
