#!/bin/bash
set -e

PLIST_NAME="com.deskauto.monitor.plist"
PLIST_DEST="$HOME/Library/LaunchAgents/$PLIST_NAME"

if [ ! -f "$PLIST_DEST" ]; then
    echo "LaunchAgent not installed at $PLIST_DEST"
    exit 1
fi

echo "Unloading LaunchAgent..."
launchctl bootout "gui/$(id -u)" "$PLIST_DEST" 2>/dev/null || true

echo "Removing plist..."
rm -f "$PLIST_DEST"

echo ""
echo "✓ deskauto uninstalled successfully!"
echo ""
echo "To reinstall:"
echo "  ./install.sh"
