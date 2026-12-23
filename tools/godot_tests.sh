#!/bin/bash
# Alle Godot-Tests von godot-next (Godot 4.7.x im PATH). Exit 1 bei einem Fehler.
#   tools/godot_tests.sh
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
P="$ROOT/godot-next"
timeout 300 godot --headless --path "$P" --editor --quit >/dev/null 2>&1
TMP=$(mktemp -d)
pruefe() { # name, argumente: laeuft fuer sich, Ergebnis nach $TMP/name
  local log code zeile
  log=$(timeout 900 godot --headless --path "$P" $2 2>&1); code=$?
  zeile=$(echo "$log" | grep -E 'smoke:|UI-Durchlauf|BOSS-SLICE.*fehler|SPIELTEST' | tail -1)
  if [ $code -eq 0 ] && ! echo "$log" | grep -q "SCRIPT ERROR"; then
    echo "OK    $2  $zeile"
  else
    echo "FEHLER $2 (exit $code)"; echo "$log" | grep -E "SCRIPT ERROR|FEHL|fehler" | head -5; touch "$TMP/rot"
  fi
}
# Alle Tests nutzen dieselben Testspeicher (user://) - je Test ein eigenes Zuhause.
for t in "--script res://tests/smoke.gd" "res://tests/ui_walk.tscn" "res://tests/turm_slice.tscn" \
         "res://tests/mond_slice.tscn" "res://tests/tod_slice.tscn" "res://tests/spieltest.tscn"; do
  XDG_DATA_HOME=$(mktemp -d -p "$TMP") pruefe x "$t" &
done
wait
fail=0; [ -e "$TMP/rot" ] && fail=1
exit $fail
