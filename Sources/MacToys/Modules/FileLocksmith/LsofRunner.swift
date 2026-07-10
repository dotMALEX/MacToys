import Foundation

/// Shells out to the built-in `lsof` to find which processes have a given
/// file (or any file under a directory) open — no special permission needed
/// beyond what any unsandboxed process already has for its own user.
enum LsofRunner {
    static func processesLocking(path: String) -> [LockingProcess] {
        var isDirectory: ObjCBool = false
        let exists = FileManager.default.fileExists(atPath: path, isDirectory: &isDirectory)
        guard exists else { return [] }

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/sbin/lsof")
        process.arguments = isDirectory.boolValue ? ["+D", path] : [path]

        let stdout = Pipe()
        process.standardOutput = stdout
        process.standardError = Pipe()

        do {
            try process.run()
        } catch {
            DebugLog.write("FileLocksmith: failed to launch lsof: \(error)")
            return []
        }

        let data = stdout.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        guard let output = String(data: data, encoding: .utf8) else { return [] }

        var byPID: [Int32: String] = [:]
        for line in output.split(separator: "\n").dropFirst() {
            let columns = line.split(separator: " ", omittingEmptySubsequences: true)
            guard columns.count >= 2, let pid = Int32(columns[1]) else { continue }
            byPID[pid] = String(columns[0])
        }

        return byPID
            .map { LockingProcess(pid: $0.key, name: $0.value) }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
}
