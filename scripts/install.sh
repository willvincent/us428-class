#!/bin/bash
# Install the US-428 class-compliant boot loader. Run from the project folder:
#   make && sudo make install
set -euo pipefail
cd "$(dirname "$0")/.."
DEST="/Library/Application Support/US428"
PLIST=/Library/LaunchDaemons/com.github.us428.boot.plist

[[ $EUID -eq 0 ]] || { echo "run with sudo"; exit 1; }
[[ -x build/us428-boot ]] || { echo "build first: make"; exit 1; }
USER_ID="${SUDO_UID:-$(stat -f %u /dev/console)}"

# The earlier user-space driver (us428-mac) loads Tascam's original firmware
# and would fight with this. Remove it if present.
if [[ -e /Library/LaunchDaemons/com.github.us428.daemon.plist ]]; then
  echo "Removing the earlier us428-mac driver (it conflicts with this)…"
  launchctl bootout system/com.github.us428.daemon 2>/dev/null || true
  launchctl bootout "gui/$USER_ID/com.github.us428.midi" 2>/dev/null || true
  rm -f /Library/LaunchDaemons/com.github.us428.daemon.plist /Library/LaunchAgents/com.github.us428.midi.plist
  rm -rf "/Library/Audio/Plug-Ins/HAL/US428.driver"
  rm -f "$DEST/us428d" "$DEST/us428-midi"; rm -rf "$DEST/firmware"
  killall coreaudiod 2>/dev/null || true
fi

launchctl bootout system/com.github.us428.boot 2>/dev/null || true
mkdir -p "$DEST"
install -m 755 build/us428-boot "$DEST/"
codesign --force --sign - "$DEST/us428-boot"
install -m 644 out/us428fw-class.ihx firmware/us428fw.ihx firmware/us428.prepad firmware/us428.rbt "$DEST/"
install -m 644 -o root -g wheel launchd/com.github.us428.boot.plist "$PLIST"
launchctl bootstrap system "$PLIST"

echo
echo "Installed. Each time the US-428 is powered on, it is booted as a standard"
echo "USB audio + MIDI device. Log: /Library/Logs/us428-boot.log"
