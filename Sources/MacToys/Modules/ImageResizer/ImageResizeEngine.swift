import Foundation
import ImageIO
import CoreGraphics

/// Downscales via ImageIO's thumbnail generator, which decodes and resizes
/// without loading the full-resolution image into memory, and preserves the
/// original format (JPEG stays JPEG, PNG stays PNG, etc).
enum ImageResizeEngine {
    static func resize(path: String, maxDimension: CGFloat) -> Bool {
        let url = URL(fileURLWithPath: path)
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return false }

        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceThumbnailMaxPixelSize: maxDimension,
            kCGImageSourceCreateThumbnailWithTransform: true,
        ]
        guard let thumbnail = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary),
              let type = CGImageSourceGetType(source) else {
            return false
        }

        let outputURL = resizedOutputURL(for: url)
        guard let destination = CGImageDestinationCreateWithURL(outputURL as CFURL, type, 1, nil) else { return false }
        CGImageDestinationAddImage(destination, thumbnail, nil)
        return CGImageDestinationFinalize(destination)
    }

    /// Never overwrites the original — saves alongside it instead.
    private static func resizedOutputURL(for url: URL) -> URL {
        let base = url.deletingPathExtension().lastPathComponent
        let ext = url.pathExtension
        return url.deletingLastPathComponent().appendingPathComponent("\(base) (resized).\(ext)")
    }
}
