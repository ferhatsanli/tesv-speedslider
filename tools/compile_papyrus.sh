#!/bin/bash
# Compile Papyrus scripts for Skyrim SE/AE with the patched Caprica.
#
#   bash compile_papyrus.sh <out_dir> <author> <script.psc> [more.psc ...]
#
# Env: TC (toolchain dir, default /tmp/skyrim-toolchain), EXTRA_IMPORTS (colon separated dirs)
# Imports used: $TC/stubs (vanilla stubs + SKSE UI.psc), SkyUI headers, the scripts' own folders.
# Handles the Linux quirks of the ported compiler:
#  - input paths must be absolute (relative paths become a broken "namespace")
#  - output is written as "<out_dir>\Name.pex" (backslash in the file name) -> renamed
#  - the PEX header stores the build path, user and machine -> rewritten to clean values
set -e
TC="${TC:-/tmp/skyrim-toolchain}"
OUT="$(realpath -m "$1")"; AUTHOR="$2"; shift 2
HERE="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$OUT"
IMPORTS=(-i "$TC/stubs" -i "$TC/skyui/dist/Data/Scripts/Headers")
IFS=':' read -ra EXTRA <<< "${EXTRA_IMPORTS:-}"
for d in "${EXTRA[@]}"; do [ -n "$d" ] && IMPORTS+=(-i "$(realpath "$d")"); done
status=0
for psc in "$@"; do
  ABS="$(realpath "$psc")"
  NAME="$(basename "$ABS" .psc)"
  # Sibling scripts are importable, but the script being compiled must not also be
  # in an import folder ("Conflicting script name"), so import a copy without it.
  SIB="$(mktemp -d)"
  for f in "$(dirname "$ABS")"/*.psc; do [ "$f" != "$ABS" ] && cp "$f" "$SIB/"; done
  IMPORTS_LOCAL=("${IMPORTS[@]}" -i "$SIB")
  LOG=$("$TC/caprica/build/Caprica/Caprica" -g skyrim \
        --skyrim-allow-unknown-events-on-non-native-class 1 --allow-unknown-events 1 \
        -f "$TC/TESV_Papyrus_Flags.flg" "${IMPORTS_LOCAL[@]}" -o "$OUT" "$ABS" 2>&1 || true)
  rm -rf "$SIB"
  echo "$LOG" | grep -v -E "^(Importing|Imported|Adding file|Compiling)|Loose input" || true
  if [ -f "$OUT\\$NAME.pex" ]; then
    mv -f "$OUT\\$NAME.pex" "$OUT/$NAME.pex"
    python3 "$HERE/pex_clean_header.py" "$OUT/$NAME.pex" "$NAME.psc" "$AUTHOR"
    python3 "$HERE/pexdump.py" "$OUT/$NAME.pex" > /dev/null && echo "OK  $NAME.pex"
  else
    echo "FAILED  $NAME.psc"; status=1
  fi
done
exit $status
