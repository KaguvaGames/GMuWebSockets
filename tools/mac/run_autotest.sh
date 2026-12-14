#!/bin/bash
# Builds the extension (macos-release preset) and the demo (Igor, VM), then runs the demo's autotest in the YoYo runner.
# Run on the Mac (over SSH is fine: the runner is started with "open" in the logged-in user's session).
#     bash tools/mac/run_autotest.sh [work dir]
# Igor's mac build stops at code signing over SSH (the keychain is locked), but the game data is made by then.
set -u
export PATH="$HOME/tools/bin:$PATH"
REPO="$(cd "$(dirname "$0")/../.." && pwd)"
WORK="${1:-/tmp/gmx_uws}"
SRC="$REPO/source/uWebSockets_gml/extensions/GMuWebSockets/source"
(cd "$SRC" && cmake --preset macos-release > /dev/null && cmake --build --preset macos-release 2>&1 | grep -E "error|warning:|FAILED") 
echo "dylib: $(lipo -info "$SRC/../libGMuWebSockets.dylib" 2>&1 | sed 's/.*are: //')"
RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
IGOR="$RT/bin/igor/osx/arm64/Igor"
UF=$(dirname "$(ls -t "$HOME/Library/Application Support/GameMakerStudio2"/*/licence.plist | head -1)")
BIN="$WORK/bin"; OUT="$WORK/out"
rm -rf "$WORK/cache" "$WORK/temp" "$BIN"; mkdir -p "$BIN" "$OUT"; rm -f "$OUT"/*
echo "runtime: $RT"
cd "$WORK"
"$IGOR" -j=8 "--project=$REPO/source/uWebSockets_gml/uWebSockets.yyp" --config=Default "--rp=$RT" "--uf=$UF" \
    "--cache=$WORK/cache" "--temp=$WORK/temp" "--of=$BIN/game.ios" "--tf=$BIN/game.zip" -r=VM -- mac PackageZip > "$OUT/igor.log" 2>&1
DATA="$BIN/assets/game.ios"
if [ ! -f "$DATA" ]; then echo "COMPILE FAILED"; grep -E "Error|error" "$OUT/igor.log" | head -30; tail -15 "$OUT/igor.log"; exit 1; fi
echo "build ok"
# the runner needs the data beside the build's other files (options.ini, libGMuWebSockets.dylib)
cp "$DATA" "$BIN/game.ios"; DATA="$BIN/game.ios"
SAVE="$HOME/Library/Application Support/com.yoyogames.macyoyorunner"
rm -f "$SAVE"/gmuws_autotest_*
open -n -a "$RT/mac/YoYo Runner.app" --args -game "$DATA" -uws_autotest
sleep 3
SECS=0
while pgrep -f "game $DATA" > /dev/null && [ $SECS -lt 240 ]; do sleep 1; SECS=$((SECS + 1)); done
if pgrep -f "game $DATA" > /dev/null; then pkill -f "game $DATA"; echo "TIMEOUT"; fi
cp "$SAVE"/gmuws_autotest_* "$OUT/" 2>/dev/null
if [ -f "$OUT/gmuws_autotest_log.txt" ]; then cat "$OUT/gmuws_autotest_log.txt"; else echo "NO gmuws_autotest_log.txt (did the runner start? is someone logged in?)"; fi
