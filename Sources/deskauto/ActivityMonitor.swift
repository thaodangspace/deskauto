import Cocoa
import Foundation

class ActivityMonitor {
    private enum State {
        case locked
        case unlockedWaitingForMouse
        case active
    }

    private var state: State = .locked
    private let logger: Logger
    private let scriptRunner: ScriptRunner
    private let onActiveScriptPath: String
    private let onDisplaySleepScriptPath: String
    private var mouseMonitor: Any?

    init(logger: Logger, scriptRunner: ScriptRunner, onActiveScriptPath: String, onDisplaySleepScriptPath: String) {
        self.logger = logger
        self.scriptRunner = scriptRunner
        self.onActiveScriptPath = onActiveScriptPath
        self.onDisplaySleepScriptPath = onDisplaySleepScriptPath
    }

    func start() {
        logger.log("ActivityMonitor starting...")

        // Register for screen lock/unlock notifications
        DistributedNotificationCenter.default().addObserver(
            self,
            selector: #selector(handleScreenUnlocked),
            name: NSNotification.Name("com.apple.screenIsUnlocked"),
            object: nil
        )

        DistributedNotificationCenter.default().addObserver(
            self,
            selector: #selector(handleScreenLocked),
            name: NSNotification.Name("com.apple.screenIsLocked"),
            object: nil
        )

        // Register for display sleep notification
        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(handleDisplaySleep),
            name: NSWorkspace.screensDidSleepNotification,
            object: nil
        )

        // On startup, assume unlocked so first mouse event triggers active script
        logger.log("Initial state: assuming unlocked")
        handleScreenUnlocked()
    }

    @objc private func handleScreenUnlocked() {
        logger.log("Screen unlocked")
        state = .unlockedWaitingForMouse
        installMouseMonitor()
    }

    @objc private func handleScreenLocked() {
        logger.log("Screen locked")
        state = .locked
        removeMouseMonitor()
    }

    @objc private func handleDisplaySleep() {
        logger.log("Display sleep detected")
        scriptRunner.runScript(onDisplaySleepScriptPath, reason: "display sleep")
    }

    private func installMouseMonitor() {
        // Don't install if already installed
        guard mouseMonitor == nil else { return }

        logger.log("Installing mouse monitor")

        mouseMonitor = NSEvent.addGlobalMonitorForEvents(
            matching: [.mouseMoved, .leftMouseDown, .rightMouseDown, .scrollWheel]
        ) { [weak self] _ in
            self?.handleMouseActivity()
        }
    }

    private func removeMouseMonitor() {
        guard let monitor = mouseMonitor else { return }
        logger.log("Removing mouse monitor")
        NSEvent.removeMonitor(monitor)
        mouseMonitor = nil
    }

    private func handleMouseActivity() {
        guard state == .unlockedWaitingForMouse else { return }

        logger.log("Mouse activity detected after unlock - transitioning to active")
        state = .active
        removeMouseMonitor()
        scriptRunner.runScript(onActiveScriptPath, reason: "became active")
    }

    deinit {
        removeMouseMonitor()
        DistributedNotificationCenter.default().removeObserver(self)
        NSWorkspace.shared.notificationCenter.removeObserver(self)
    }
}
