import Foundation

class ScriptRunner {
    private let logger: Logger
    private let queue = DispatchQueue(label: "com.deskauto.scriptrunner", qos: .utility)

    init(logger: Logger) {
        self.logger = logger
    }

    func runScript(_ scriptPath: String, reason: String) {
        queue.async { [weak self] in
            guard let self = self else { return }

            // Validate script exists
            guard FileManager.default.fileExists(atPath: scriptPath) else {
                self.logger.log("Script not found: \(scriptPath)")
                return
            }

            // Check if executable
            guard FileManager.default.isExecutableFile(atPath: scriptPath) else {
                self.logger.log("Script not executable: \(scriptPath)")
                return
            }

            self.logger.log("Running script: \(scriptPath) (reason: \(reason))")

            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/bin/bash")
            process.arguments = [scriptPath]

            let outputPipe = Pipe()
            let errorPipe = Pipe()
            process.standardOutput = outputPipe
            process.standardError = errorPipe

            do {
                try process.run()
                process.waitUntilExit()

                let outputData = outputPipe.fileHandleForReading.readDataToEndOfFile()
                let errorData = errorPipe.fileHandleForReading.readDataToEndOfFile()

                let output = String(data: outputData, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                let error = String(data: errorData, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

                if process.terminationStatus == 0 {
                    self.logger.log("Script completed successfully: \(scriptPath)")
                    if !output.isEmpty {
                        self.logger.log("  stdout: \(output)")
                    }
                } else {
                    self.logger.log("Script failed with status \(process.terminationStatus): \(scriptPath)")
                    if !error.isEmpty {
                        self.logger.log("  stderr: \(error)")
                    }
                }
            } catch {
                self.logger.log("Failed to run script \(scriptPath): \(error)")
            }
        }
    }
}
