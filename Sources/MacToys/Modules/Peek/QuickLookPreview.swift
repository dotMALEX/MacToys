import Foundation

/// macOS already ships an excellent preview tool — Quick Look, normally
/// triggered by pressing Space on a Finder selection. `qlmanage -p` is the
/// command-line entry point to the same preview, wrapped here so it's also
/// reachable via a MacToys shortcut.
enum QuickLookPreview {
    static func preview(paths: [String]) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/qlmanage")
        process.arguments = ["-p"] + paths
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        try? process.run()
    }
}
