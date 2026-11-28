#!/bin/bash
# Collect everything needed to debug the US-428 into one text file on the Desktop.
#   sudo scripts/collect-diagnostics.sh            (unit booted, class mode)
#   sudo scripts/collect-diagnostics.sh --boot     (power-cycle first: also logs the boot)
set -uo pipefail
cd "$(dirname "$0")/.."
[[ $EUID -eq 0 ]] || { echo "run with sudo"; exit 1; }
USER_HOME=$(eval echo "~${SUDO_USER:-$USER}")
OUT="$USER_HOME/Desktop/us428-diagnostics-$(date +%Y%m%d-%H%M%S).txt"
BOOT=build/us428-boot; FW=build
[[ -x $BOOT ]] || { BOOT="/Library/Application Support/US428/us428-boot"; FW="/Library/Application Support/US428"; }

section() { printf '\n==================== %s\n' "$1"; }
{
  section "system"
  sw_vers; uname -m; date
  section "us428 files"
  ls -la "$FW" 2>&1 | head -20
  [[ -f /Library/LaunchDaemons/com.github.us428.boot.plist ]] && echo "launchd job installed" || echo "launchd job not installed"
  section "boot log (installed loader)"
  tail -40 /Library/Logs/us428-boot.log 2>/dev/null || echo "(none)"
  if [[ "${1:-}" == "--boot" ]]; then
    section "boot with diagnostics (switch the US-428 off and on now)"
    "$BOOT" -d -v -w 60 -f "$FW" 2>&1
  else
    section "current state"
    "$BOOT" -d -w 3 -f "$FW" 2>&1
  fi
  section "USB (System Information)"
  system_profiler SPUSBDataType 2>/dev/null | grep -B3 -A18 -i "us-428\|tascam\|1604"
  section "IORegistry"
  ioreg -p IOUSB -l -w0 2>/dev/null | grep -A60 -i '"USB Product Name" = "US-428"' | head -80
  section "audio devices"
  system_profiler SPAudioDataType 2>/dev/null | grep -A14 -i "us-428" || echo "(no US-428 audio device)"
  section "kernel / USB audio log (last 10 min)"
  log show --last 10m --style compact \
      --predicate 'eventMessage CONTAINS[c] "us-428" OR eventMessage CONTAINS[c] "1604" OR (process == "kernel" AND eventMessage CONTAINS[c] "audio")' 2>/dev/null | tail -80
  section "coreaudiod log (last 10 min)"
  log show --last 10m --style compact --predicate 'process == "coreaudiod" AND eventMessage CONTAINS[c] "usb"' 2>/dev/null | tail -60
  section "MIDI"
  ls "$USER_HOME/Library/Audio/MIDI Configurations" 2>/dev/null
} > "$OUT" 2>&1
chown "${SUDO_USER:-$USER}" "$OUT" 2>/dev/null
echo "Saved: $OUT"
echo "Send that file back, plus what you heard and saw."
