import Foundation

/// Minimal append-only file logger for diagnosing permission/event issues.
enum DebugLog {
    static let url = URL(fileURLWithPath: NSString(string: "~/Library/Logs/MacToys.log").expandingTildeInPath)

    static func write(_ message: String) {
        let line = "\(ISO8601DateFormatter().string(from: Date())) \(message)\n"
        guard let data = line.data(using: .utf8) else { return }

        if FileManager.default.fileExists(atPath: url.path) {
            if let handle = try? FileHandle(forWritingTo: url) {
                handle.seekToEndOfFile()
                handle.write(data)
                try? handle.close()
            }
        } else {
            try? data.write(to: url)
        }
    }
}
