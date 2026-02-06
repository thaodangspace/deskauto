#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLIST_NAME="com.deskauto.monitor.plist"
PLIST_DEST="$HOME/Library/LaunchAgents/$PLIST_NAME"

echo "Building deskauto..."
cd "$SCRIPT_DIR"
swift build -c release

echo "Ensuring scripts are executable..."
chmod +x "$SCRIPT_DIR/scripts/on-active.sh"
chmod +x "$SCRIPT_DIR/scripts/on-display-sleep.sh"

echo "Creating LaunchAgent plist..."
sed -e "s|__INSTALL_DIR__|$SCRIPT_DIR|g" \
    -e "s|__HOME__|$HOME|g" \
    "$SCRIPT_DIR/$PLIST_NAME" > "$PLIST_DEST"

echo "Unloading existing LaunchAgent (if any)..."
launchctl bootout "gui/$(id -u)" "$PLIST_DEST" 2>/dev/null || true

echo "Loading LaunchAgent..."
launchctl bootstrap "gui/$(id -u)" "$PLIST_DEST"

echo ""
echo "✓ deskauto installed successfully!"
echo ""
echo "To verify it's running:"
echo "  launchctl list | grep deskauto"
echo ""
echo "To view logs:"
echo "  tail -f ~/Library/Logs/deskauto.log"
echo ""
echo "To uninstall:"
echo "  ./uninstall.sh"
