#!/usr/bin/env bash
# AgentIO: rebind AlphaRing's menu to F8 and L3+R3, then show the log status.
EXE=$(find ~/.local/share/Steam/steamapps/common /run/media -iname 'MCC-Win64-Shipping.exe' 2>/dev/null | head -1)
[ -z "$EXE" ] && { echo "!! MCC-Win64-Shipping.exe not found"; exit 1; }
WIN64=$(dirname "$EXE")
CFG="$WIN64/alpha_ring_menu.cfg"
LOG="$WIN64/alpharing.log"
OUT=~/agentio-halo-03.txt
{
echo "== AgentIO Halo step 03, $(date) =="
if [ ! -f "$CFG" ]; then echo "!! no alpha_ring_menu.cfg (launch MCC once first)"; exit 1; fi
[ -f "$CFG.agentio.bak" ] || { cp "$CFG" "$CFG.agentio.bak" && echo "Backed up the config to alpha_ring_menu.cfg.agentio.bak"; }
# Only rewrite when needed, so the file's time marks when the buttons were set.
if ! grep -q '^open_menu_keyboard=F8$' "$CFG" || ! grep -q '^open_menu_controller=LEFT_THUMB+RIGHT_THUMB$' "$CFG"; then
  sed -i -E 's/^open_menu_keyboard=.*/open_menu_keyboard=F8/; s/^open_menu_controller=.*/open_menu_controller=LEFT_THUMB+RIGHT_THUMB/' "$CFG"
  echo "Set the new menu buttons."
fi
echo
echo "-- Menu buttons now:"
grep -E '^open_menu' "$CFG" | sed 's/^/   /'
echo "   (config last changed: $(date -r "$CFG"))"
echo
if [ -f "$LOG" ]; then
  echo "-- Log last written: $(date -r "$LOG")"
  if [ "$LOG" -nt "$CFG" ]; then echo "ok  the log is from a launch AFTER the buttons were set"
  else echo "-- the log is older than the button change: launch MCC and test, then run ./run.sh again"; fi
  echo
  echo "-- Warnings and errors in the log:"
  grep -i -E 'warn|error|fail|not found|disabled' "$LOG" | grep -v 'only supports the steam' | head -20 | cut -c1-150
  echo "   (end)"
  echo
  echo "-- Last 8 lines:"
  tail -n 8 "$LOG" | cut -c1-150
fi
echo "== end =="
} 2>&1 | tee "$OUT"
echo "(saved to $OUT)"
