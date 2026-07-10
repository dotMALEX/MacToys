import AppKit

/// Scans the standard app directories (non-recursively — matches how most
/// installed apps are actually laid out) fresh each time the palette opens.
/// A few hundred `.app` bundles scan in well under the time it takes to
/// notice, so there's no need for a persistent cache to keep in sync.
enum AppCommandSource {
    private static let searchDirectories = [
        "/Applications",
        "/System/Applications",
        "/System/Applications/Utilities",
        NSHomeDirectory() + "/Applications",
    ]

    static func scan() -> [PaletteCommand] {
        var seenNames = Set<String>()
        var commands: [PaletteCommand] = []
        let fileManager = FileManager.default

        for directory in searchDirectories {
            guard let entries = try? fileManager.contentsOfDirectory(atPath: directory) else { continue }
            for entry in entries where entry.hasSuffix(".app") {
                let name = (entry as NSString).deletingPathExtension
                guard seenNames.insert(name.lowercased()).inserted else { continue }

                let path = directory + "/" + entry
                let icon = NSWorkspace.shared.icon(forFile: path)
                commands.append(PaletteCommand(title: name, subtitle: "Application", icon: icon) {
                    NSWorkspace.shared.open(URL(fileURLWithPath: path))
                })
            }
        }

        return commands.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }
}
