import Foundation

enum TemplateInstaller {
    static func copy(template: URL, into targetFolder: String) throws -> URL {
        let folderURL = URL(fileURLWithPath: targetFolder, isDirectory: true)
        let destination = uniqueDestination(for: template.lastPathComponent, in: folderURL)
        try FileManager.default.copyItem(at: template, to: destination)
        return destination
    }

    private static func uniqueDestination(for name: String, in folder: URL) -> URL {
        let base = (name as NSString).deletingPathExtension
        let ext = (name as NSString).pathExtension
        var candidate = folder.appendingPathComponent(name)
        var counter = 2
        while FileManager.default.fileExists(atPath: candidate.path) {
            let newName = ext.isEmpty ? "\(base) \(counter)" : "\(base) \(counter).\(ext)"
            candidate = folder.appendingPathComponent(newName)
            counter += 1
        }
        return candidate
    }
}
