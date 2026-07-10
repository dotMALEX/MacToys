import AppKit
import ScreenCaptureKit

/// A small floating panel showing a live, continuously updated capture of
/// one window via ScreenCaptureKit. Non-interactive — macOS has no API to
/// forward clicks into another process's window content, so this is a
/// preview only (PowerToys' "thumbnail" mode, not its Windows-only
/// interactive "reparent" mode).
final class CropAndLockWindowController: NSWindowController, NSWindowDelegate, SCStreamOutput, SCStreamDelegate {
    var onClose: (() -> Void)?

    private let windowID: CGWindowID
    private var stream: SCStream?
    private let ciContext = CIContext()
    private var imageView: NSImageView!

    init(windowID: CGWindowID, title: String, initialSize: CGSize) {
        self.windowID = windowID

        let panel = NSPanel(contentRect: NSRect(origin: .zero, size: initialSize),
                             styleMask: [.titled, .closable, .resizable, .utilityWindow],
                             backing: .buffered,
                             defer: false)
        panel.title = "\(title) (Live)"
        panel.level = .floating
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        panel.minSize = NSSize(width: 120, height: 90)

        super.init(window: panel)
        panel.delegate = self

        let view = NSImageView(frame: NSRect(origin: .zero, size: initialSize))
        view.imageScaling = .scaleProportionallyUpOrDown
        view.autoresizingMask = [.width, .height]
        panel.contentView = view
        imageView = view

        panel.center()
        Task { await startCapture(size: initialSize) }
    }

    required init?(coder: NSCoder) { fatalError() }

    func closeThumbnail() {
        window?.close()
    }

    private func startCapture(size: CGSize) async {
        do {
            let content = try await SCShareableContent.current
            guard let scWindow = content.windows.first(where: { $0.windowID == windowID }) else {
                DebugLog.write("CropAndLock: source window not found (already closed?)")
                closeThumbnail()
                return
            }

            let filter = SCContentFilter(desktopIndependentWindow: scWindow)
            let config = SCStreamConfiguration()
            config.width = max(Int(size.width), 1)
            config.height = max(Int(size.height), 1)
            config.minimumFrameInterval = CMTime(value: 1, timescale: 15)
            config.showsCursor = false
            config.queueDepth = 3

            let stream = SCStream(filter: filter, configuration: config, delegate: self)
            try stream.addStreamOutput(self, type: .screen, sampleHandlerQueue: .main)
            try await stream.startCapture()
            self.stream = stream
        } catch {
            DebugLog.write("CropAndLock: failed to start capture: \(error)")
            closeThumbnail()
        }
    }

    // MARK: - SCStreamOutput

    func stream(_ stream: SCStream, didOutputSampleBuffer sampleBuffer: CMSampleBuffer, of outputType: SCStreamOutputType) {
        // sampleHandlerQueue was set to .main, so this already runs on the main thread.
        guard outputType == .screen, sampleBuffer.isValid,
              let imageBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            return
        }
        let ciImage = CIImage(cvImageBuffer: imageBuffer)
        guard let cgImage = ciContext.createCGImage(ciImage, from: ciImage.extent) else { return }
        imageView.image = NSImage(cgImage: cgImage, size: NSSize(width: cgImage.width, height: cgImage.height))
    }

    // MARK: - SCStreamDelegate

    func stream(_ stream: SCStream, didStopWithError error: Error) {
        DebugLog.write("CropAndLock: stream stopped: \(error)")
        DispatchQueue.main.async { [weak self] in self?.closeThumbnail() }
    }

    // MARK: - NSWindowDelegate

    func windowWillClose(_ notification: Notification) {
        let capturedStream = stream
        stream = nil
        Task { try? await capturedStream?.stopCapture() }
        onClose?()
    }
}
