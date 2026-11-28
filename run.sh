#!/usr/bin/env bash
# AgentIO runner: get the latest instructions from GitHub, then run whatever
# script Claude has queued up in current.txt. Just run:  ./run.sh
{
cd "$(dirname "$(readlink -f "$0")")" || exit 1

# Pull first, then restart with the freshly pulled copy of this file
# (so an update to run.sh itself takes effect straight away).
if [ -z "$AGENTIO_PULLED" ]; then
  echo "== Getting the latest from GitHub =="
  git pull --ff-only || { echo "!! git pull failed (see above)"; exit 1; }
  AGENTIO_PULLED=1 exec bash "$0" "$@"
fi

NEXT=$(grep -v '^\s*#' current.txt 2>/dev/null | grep -v '^\s*$' | head -1)
if [ -z "$NEXT" ] || [ ! -f "$NEXT" ]; then
  echo "!! Nothing to run yet (current.txt is empty or names a missing file: '$NEXT')"
  exit 1
fi
chmod +x "$NEXT"
echo "== Running $NEXT =="
INFO="${NEXT%-*}-instructions.txt"
[ -f "$INFO" ] && echo "   (instructions: $INFO)"
echo
"./$NEXT" "$@"
exit $?
}
