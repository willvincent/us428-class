#!/bin/bash
set -uo pipefail
[[ $EUID -eq 0 ]] || { echo "run with sudo"; exit 1; }
launchctl bootout system/com.github.us428.boot 2>/dev/null
rm -f /Library/LaunchDaemons/com.github.us428.boot.plist
DEST="/Library/Application Support/US428"
rm -f "$DEST/us428-boot" "$DEST/us428fw-class.ihx" "$DEST/us428fw.ihx" "$DEST/us428.prepad" "$DEST/us428.rbt"
rmdir "$DEST" 2>/dev/null
echo "Removed. Power-cycle the US-428 to return it to its unbooted state."
