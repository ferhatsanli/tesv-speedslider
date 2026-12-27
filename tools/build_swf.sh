#!/bin/bash
# Compile an ActionScript 2 frame script into a Scaleform SWF (stage 1280x720, SWF v8).
#
#   bash build_swf.sh <frame1.as> <out.swf>
#
# Env: TC (toolchain dir). Uses FFDec -importScript on the empty base.swf made by setup.
# Verifies the result by decompiling it again and printing the function list.
set -e
TC="${TC:-/tmp/skyrim-toolchain}"
AS="$(realpath "$1")"; OUT="$(realpath -m "$2")"
WORK="$(mktemp -d)"
mkdir -p "$WORK/imp/scripts/frame_1" "$(dirname "$OUT")"
cp "$AS" "$WORK/imp/scripts/frame_1/DoAction.as"
java -jar "$TC/ffdec/ffdec.jar" -importScript "$TC/base.swf" "$OUT" "$WORK/imp" 2>&1 | grep -v "Picked up" | grep -i -E "error|warn" || true
java -jar "$TC/ffdec/ffdec.jar" -export script "$WORK/exp" "$OUT" 2>&1 | grep -v "Picked up" | grep -i -E "error" || true
[ -f "$WORK/exp/scripts/frame_1/DoAction.as" ] || { echo "SWF build FAILED"; exit 1; }
echo "OK  $(basename "$OUT") ($(stat -c %s "$OUT") bytes). Functions:"
grep -o -E "^function [A-Za-z0-9_]+" "$WORK/exp/scripts/frame_1/DoAction.as" | sed 's/^/   /'
