import Foundation

class Logger {
    private let logFilePath: String?
    private let dateFormatter: DateFormatter

    init(logFilePath: String? = nil) {
        self.logFilePath = logFilePath
        self.dateFormatter = DateFormatter()
        self.dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss.SSS"
    }

    func log(_ message: String) {
        let timestamp = dateFormatter.string(from: Date())
        let logMessage = "[\(timestamp)] \(message)"

        // Always log to stderr
        fputs(logMessage + "\n", stderr)
        fflush(stderr)

        // Also log to file if specified
        if let logFilePath = logFilePath {
            if let data = (logMessage + "\n").data(using: .utf8) {
                if FileManager.default.fileExists(atPath: logFilePath) {
                    if let fileHandle = FileHandle(forWritingAtPath: logFilePath) {
                        fileHandle.seekToEndOfFile()
                        fileHandle.write(data)
                        fileHandle.closeFile()
                    }
                } else {
                    try? data.write(to: URL(fileURLWithPath: logFilePath), options: .atomic)
                }
            }
        }
    }
}
