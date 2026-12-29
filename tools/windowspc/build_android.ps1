# Builds the Android .so files (arm64-v8a, armeabi-v7a, x86_64) on the Windows PC (run over SSH).
# Needs an NDK: pass -Ndk <path> or set ANDROID_NDK_HOME. Logs: %TEMP%\gmuwebsockets\android_<abi>.log
param([string]$Ndk = $env:ANDROID_NDK_HOME)
$ErrorActionPreference = 'Continue'
$env:PATH = "C:\SDKs\tools\cmake-4.5.1-windows-x86_64\bin;C:\SDKs\tools\ninja;$env:PATH"
$env:ANDROID_NDK_HOME = $Ndk; New-Item -ItemType Directory -Force "$env:TEMP\gmuwebsockets" | Out-Null
Set-Location "$PSScriptRoot\..\..\source\uWebSockets_gml\extensions\GMuWebSockets\source"
foreach ($abi in 'arm64-v8a', 'armeabi-v7a', 'x86_64') {
    $log = "$env:TEMP\gmuwebsockets\android_$abi.log"
    cmake --preset "android-$abi-release" *> $log
    cmake --build --preset "android-$abi-release" *>> $log
    "$abi exit: $LASTEXITCODE"
    Select-String -Path $log -Pattern ': error|: warning|FAILED' | ForEach-Object { $_.Line } | Select-Object -Unique -First 20
}
Get-ChildItem -Recurse ..\AndroidSource -Filter *.so | ForEach-Object { "{0}  {1}" -f $_.FullName, $_.Length }
