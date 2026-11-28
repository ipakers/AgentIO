#!/usr/bin/env bash
# AgentIO: install AlphaRing with the mod's own Linux installer
# (github.com/kirklandsig/AlphaRing, tools/install/install_linux.py).
# Quit Steam first so the launch options can be set.
mkdir -p ~/agentio && cd ~/agentio || exit 1
if pgrep -x steam >/dev/null; then
  echo "!! Steam is still running. Quit it (Steam menu > Exit), then run this again."
  exit 1
fi
curl -sL -o install_linux.py https://raw.githubusercontent.com/kirklandsig/AlphaRing/main/tools/install/install_linux.py || { echo "!! download failed"; exit 1; }
python3 install_linux.py --skip-eac-prompt 2>&1 | tee ~/agentio-halo-install.txt
echo "(saved to ~/agentio-halo-install.txt)  Now reopen Steam and launch MCC."
