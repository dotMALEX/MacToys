import ScreenCaptureKit

enum FullScreenCapture {
    static func captureMainDisplay() async -> CGImage? {
        do {
            let content = try await SCShareableContent.current
            guard let display = content.displays.first else { return nil }

            let filter = SCContentFilter(display: display, excludingWindows: [])
            let config = SCStreamConfiguration()
            config.width = display.width
            config.height = display.height
            config.showsCursor = false

            return try await SCScreenshotManager.captureImage(contentFilter: filter, configuration: config)
        } catch {
            DebugLog.write("ZoomIt: capture failed: \(error)")
            return nil
        }
    }
}
