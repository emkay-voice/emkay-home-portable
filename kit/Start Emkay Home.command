#!/bin/bash
# Start Emkay Home on this Mac. Double-click it (the first time: right-click,
# Open – see README.txt).
# Files from a downloaded zip are quarantined by macOS; this one was let
# through, so let the rest of the kit through too.
HERE="$(cd "$(dirname "$0")" && pwd)"
xattr -dr com.apple.quarantine "$HERE" 2>/dev/null
exec bash "$HERE/unix/emkay-home.sh" start
