#!/usr/bin/env bash
# AgentIO: skip MCC's startup intro video by renaming it (reversible).
#   ./run.sh          turns the intro off
#   ./run.sh undo     puts it back
EXE=$(find ~/.local/share/Steam/steamapps/common /run/media -iname 'MCC-Win64-Shipping.exe' 2>/dev/null | head -1)
[ -z "$EXE" ] && { echo "!! MCC not found"; exit 1; }
MCC=$(dirname "$(dirname "$(dirname "$EXE")")")        # .../MCC
MOV=$(find "$MCC" -maxdepth 2 -type d -iname movies | head -1)
[ -z "$MOV" ] && { echo "!! no Movies folder under $MCC"; exit 1; }
echo "Movies folder: $MOV"
if [ "$1" = "undo" ]; then
  for f in "$MOV"/*.agentio-off; do [ -e "$f" ] && mv -v "$f" "${f%.agentio-off}"; done
else
  N=0
  for f in "$MOV"/*; do
    case "$(basename "$f" | tr A-Z a-z)" in fms_logo_microsoft*.bk2) mv -v "$f" "$f.agentio-off"; N=$((N+1));; esac
  done
  [ "$N" = 0 ] && echo "-- no intro file to rename (already off, or named differently; see the list below)"
fi
echo
echo "-- Videos in the folder now:"
ls -1 "$MOV" | sed 's/^/   /'
