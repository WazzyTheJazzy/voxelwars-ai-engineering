#!/usr/bin/env bash
# Usage: test/run.sh [name-filter]
#   Needs: python3 and the `luau` CLI (https://github.com/luau-lang/luau/releases) on PATH or in $LUAU.
set -e
cd "$(dirname "$0")"
python3 tools/bundle.py > /dev/null
mkdir -p build
printf 'return %s\n' "\"${1:-}\"" > build/Filter.luau
for mode in immediate deferred; do
  printf 'return "%s"\n' "$mode" > build/Mode.luau
  "${LUAU:-luau}" run.luau
done
