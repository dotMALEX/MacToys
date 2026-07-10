import Foundation

/// Shells out to the built-in `screencapture -i` for interactive region
/// selection — the same tool behind ⌘⇧4. As a first-party Apple binary it
/// handles its own screen-recording authorization, so this doesn't need
/// MacToys to hold Screen Recording permission itself.
enum ScreenRegionCapture {
    static func captureInteractive(completion: @escaping (URL?) -> Void) {
        let tempURL = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("mactoys_ocr_\(UUID().uuidString).png")

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
        process.arguments = ["-i", "-x", tempURL.path]
        process.terminationHandler = { _ in
            DispatchQueue.main.async {
                completion(FileManager.default.fileExists(atPath: tempURL.path) ? tempURL : nil)
            }
        }

        do {
            try process.run()
        } catch {
            completion(nil)
        }
    }
}
