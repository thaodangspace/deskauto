import Cocoa
import Foundation

// Parse command-line arguments
var onActiveScriptPath = "scripts/on-active.sh"
var onDisplaySleepScriptPath = "scripts/on-display-sleep.sh"
var logFilePath: String?

let args = CommandLine.arguments
var i = 1
while i < args.count {
    switch args[i] {
    case "--on-active":
        if i + 1 < args.count {
            onActiveScriptPath = args[i + 1]
            i += 2
        } else {
            fputs("Error: --on-active requires a path argument\n", stderr)
            exit(1)
        }
    case "--on-display-sleep":
        if i + 1 < args.count {
            onDisplaySleepScriptPath = args[i + 1]
            i += 2
        } else {
            fputs("Error: --on-display-sleep requires a path argument\n", stderr)
            exit(1)
        }
    case "--log-file":
        if i + 1 < args.count {
            logFilePath = args[i + 1]
            i += 2
        } else {
            fputs("Error: --log-file requires a path argument\n", stderr)
            exit(1)
        }
    default:
        fputs("Unknown argument: \(args[i])\n", stderr)
        fputs("Usage: deskauto [--on-active PATH] [--on-display-sleep PATH] [--log-file PATH]\n", stderr)
        exit(1)
    }
}

// Convert relative paths to absolute paths
func absolutePath(_ path: String) -> String {
    if path.hasPrefix("/") {
        return path
    }
    return FileManager.default.currentDirectoryPath + "/" + path
}

onActiveScriptPath = absolutePath(onActiveScriptPath)
onDisplaySleepScriptPath = absolutePath(onDisplaySleepScriptPath)
if let logFile = logFilePath {
    logFilePath = absolutePath(logFile)
}

// Initialize components
let logger = Logger(logFilePath: logFilePath)
let scriptRunner = ScriptRunner(logger: logger)
let activityMonitor = ActivityMonitor(
    logger: logger,
    scriptRunner: scriptRunner,
    onActiveScriptPath: onActiveScriptPath,
    onDisplaySleepScriptPath: onDisplaySleepScriptPath
)

logger.log("deskauto starting...")
logger.log("  on-active script: \(onActiveScriptPath)")
logger.log("  on-display-sleep script: \(onDisplaySleepScriptPath)")
if let logFile = logFilePath {
    logger.log("  log file: \(logFile)")
}

// Configure NSApp to run without Dock icon
NSApplication.shared.setActivationPolicy(.prohibited)

// Start monitoring
activityMonitor.start()

// Run the application event loop
NSApplication.shared.run()
