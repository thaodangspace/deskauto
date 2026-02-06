# deskauto - macOS Event Monitor

A Swift command-line tool that runs as a LaunchAgent, triggering shell scripts on two events:
1. **Mac becomes active**: screen unlock + first mouse event
2. **Display sleeps**: display-only sleep (not system sleep)

## Features

- **No special permissions required** - Uses only public macOS APIs
- **Lightweight** - Runs as background process with no Dock icon
- **Customizable** - Easily modify shell scripts to perform any actions
- **Reliable** - Auto-starts on login via LaunchAgent

## Installation

```bash
./install.sh
```

This will:
- Build the Swift executable in release mode
- Install as a LaunchAgent that starts automatically on login
- Configure logging to `~/Library/Logs/deskauto.log`

## Verification

Check that it's running:
```bash
launchctl list | grep deskauto
```

View live logs:
```bash
tail -f ~/Library/Logs/deskauto.log
```

View script output:
```bash
tail -f /tmp/deskauto.log
```

## Testing

### Manual test
1. Run in foreground to see live output:
   ```bash
   .build/release/deskauto
   ```
2. Lock screen (Ctrl+Cmd+Q)
3. Unlock and move mouse
4. Check output for state transitions and script execution

### Display sleep test
```bash
pmset displaysleepnow
```
Check that `on-display-sleep.sh` runs.

### LaunchAgent test
After running `install.sh`:
```bash
tail -f ~/Library/Logs/deskauto.log
```
Lock/unlock and move mouse to verify.

## Customization

Edit the shell scripts to perform your desired actions:

- `scripts/on-active.sh` - Runs when Mac becomes active (unlock + mouse event)
- `scripts/on-display-sleep.sh` - Runs when display goes to sleep

Both scripts have access to:
- Standard PATH including Homebrew binaries (`/opt/homebrew/bin`)
- All environment variables

## Uninstall

```bash
./uninstall.sh
```

## Architecture

### State Machine
```
.locked  ──[screenUnlocked]──>  .unlockedWaitingForMouse  ──[mouseEvent]──>  .active
   ^                                                                            |
   └─────────────────────────[screenLocked]─────────────────────────────────────┘
```

Display sleep triggers script independently of state.

### Files

- `Package.swift` - Swift Package Manager configuration
- `Sources/deskauto/`
  - `main.swift` - Entry point, argument parsing, NSApp setup
  - `ActivityMonitor.swift` - State machine and event observers
  - `ScriptRunner.swift` - Async shell script execution
  - `Logger.swift` - Timestamped logging
- `scripts/` - User-editable shell scripts
- `com.deskauto.monitor.plist` - LaunchAgent template
- `install.sh` / `uninstall.sh` - Installation scripts

### macOS APIs Used

| Event | API | Permissions |
|-------|-----|-------------|
| Screen unlock | `DistributedNotificationCenter` → `com.apple.screenIsUnlocked` | None |
| Screen lock | `DistributedNotificationCenter` → `com.apple.screenIsLocked` | None |
| Mouse activity | `NSEvent.addGlobalMonitorForEvents(matching:)` | None (mouse only) |
| Display sleep | `NSWorkspace.screensDidSleepNotification` | None |

## Requirements

- macOS 13.0 or later
- Swift 5.9 or later
