#!/usr/bin/env bash
# AgentIO: show AlphaRing's log and menu config. Read-only.
OUT=~/agentio-halo-log.txt
{
echo "== AgentIO Halo log, $(date) =="
EXE=$(find ~/.local/share/Steam/steamapps/common /run/media -iname 'MCC-Win64-Shipping.exe' 2>/dev/null | head -1)
[ -z "$EXE" ] && { echo "!! MCC-Win64-Shipping.exe not found"; exit 0; }
WIN64=$(dirname "$EXE")
LOG="$WIN64/alpharing.log"
CFG="$WIN64/alpha_ring_menu.cfg"

if [ -f "$LOG" ]; then
  echo "Log last written: $(date -r "$LOG")   ($(wc -l < "$LOG") lines)"
  echo
  echo "-- Key lines (startup, version, warnings, errors):"
  grep -n -i -E 'Started|disabled|Initialized|Game Version|warn|error|fail|could not|unsupported|not supported|offset|render|d3d|swap|hook|input|menu|xinput' "$LOG" | head -40 | cut -c1-150
  echo
  echo "-- Last 12 lines:"
  tail -n 12 "$LOG" | cut -c1-150
else
  echo "!! no alpharing.log in $WIN64"
fi

echo
echo "-- Menu hotkey config (alpha_ring_menu.cfg):"
if [ -f "$CFG" ]; then grep -v '^\s*#' "$CFG" | grep -v '^\s*$'; else echo "   (none)"; fi

echo
echo "-- MCC version (from the game's files):"
grep -a -o -m1 -E '1\.[0-9]{4}\.[0-9]+\.[0-9]+' "$WIN64/../../../mcclauncher.exe" 2>/dev/null | head -1 || true
ls "$WIN64/../.." 2>/dev/null | head -0
echo "== end =="
} 2>&1 | tee "$OUT"
echo "(saved to $OUT)"
