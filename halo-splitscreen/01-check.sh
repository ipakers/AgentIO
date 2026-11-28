#!/usr/bin/env bash
# AgentIO: Halo MCC + AlphaRing check. Read-only: changes nothing.
OUT=~/agentio-halo-check.txt
EXPECT_SIZE=2078720
EXPECT_SHA=6c836b36dec443fb986ab0c67444de5d26e27b51a34e7d71d19529e46dc56650
APP=976730

{
echo "== AgentIO Halo check, $(date) =="
STEAM=""
for r in ~/.local/share/Steam ~/.steam/steam ~/.steam/root ~/.var/app/com.valvesoftware.Steam/.local/share/Steam; do
  [ -d "$r/steamapps" ] && STEAM=$(readlink -f "$r") && break
done
echo "Steam folder: ${STEAM:-!! not found}"

EXE=$(find "$STEAM/steamapps/common" /run/media -iname 'MCC-Win64-Shipping.exe' 2>/dev/null | head -1)
if [ -z "$EXE" ]; then echo "!! MCC-Win64-Shipping.exe not found"; exit 0; fi
WIN64=$(dirname "$EXE")
echo "Game folder: $WIN64"
case "$WIN64" in */MCC/Binaries/Win64) echo "ok  folder path matches the mod's docs";; *) echo "-- folder path differs from MCC/Binaries/Win64 (may be fine)";; esac

echo
echo "-- WTSAPI32 files in the game folder:"
N=0
while IFS= read -r f; do
  N=$((N+1)); s=$(stat -c %s "$f"); h=$(sha256sum "$f" | cut -d' ' -f1)
  echo "   $(basename "$f")  $s bytes  sha256 ${h:0:12}..."
  if [ "$h" = "$EXPECT_SHA" ]; then echo "ok  this is AlphaRing v2.0.2"
  else echo "!! not the v2.0.2 DLL (expected $EXPECT_SIZE bytes, sha256 ${EXPECT_SHA:0:12}...)"; fi
done < <(find "$WIN64" -maxdepth 1 -iname 'wtsapi32*')
[ "$N" = 0 ] && echo "!! no WTSAPI32.dll next to the game exe"
[ "$N" -gt 1 ] && echo "!! more than one WTSAPI32 file: Linux sees different capitalisation as different files"
[ -f "$WIN64/WTSAPI32.dll" ] || echo "!! no file named exactly WTSAPI32.dll"

echo
echo "-- Signs the mod has run:"
L=$(find "$WIN64" "$STEAM/steamapps/compatdata/$APP" -iname 'alpharing*.log' 2>/dev/null | head -3)
if [ -n "$L" ]; then echo "ok  log found:"; for f in $L; do echo "   $f"; tail -n 15 "$f" | sed 's/^/     | /'; done
else echo "!! no alpharing.log anywhere: the mod has never loaded"; fi
C=$(find "$WIN64" -maxdepth 1 -iname 'alpha_ring*' 2>/dev/null)
[ -n "$C" ] && echo "ok  config file: $C"

echo
echo "-- Launch options (from Steam's config):"
for lc in "$STEAM"/userdata/*/config/localconfig.vdf; do
  [ -f "$lc" ] || continue
  LO=$(awk -v app="\"$APP\"" '$1==app{f=1} f&&/LaunchOptions/{print; exit}' "$lc")
  echo "   ${LO:-(none set)}"
  case "$LO" in *WTSAPI32=n,b*) echo "ok  override present";; *) echo "!! WINEDLLOVERRIDES=\"WTSAPI32=n,b\" missing";; esac
done

echo
echo "-- Proton for MCC:"
T=$(awk -v app="\"$APP\"" '$1==app{f=1} f&&/"name"/{print $2; exit}' "$STEAM/config/config.vdf" 2>/dev/null)
echo "   ${T:-(Steam default)}"

echo
echo "-- Visual C++ runtime in MCC's Proton prefix:"
W="$STEAM/steamapps/compatdata/$APP/pfx/winetricks.log"
if grep -qi vcrun2022 "$W" 2>/dev/null; then echo "ok  vcrun2022 installed"; else echo "!! vcrun2022 not recorded in winetricks.log"; fi

echo
echo "-- Proton log (only if you launched with PROTON_LOG=1):"
if [ -f ~/steam-$APP.log ]; then grep -i wtsapi32 ~/steam-$APP.log | head -8 | sed 's/^/   /'; else echo "   (none)"; fi
echo
echo "== end =="
} 2>&1 | tee "$OUT"
echo "(saved to $OUT)"
