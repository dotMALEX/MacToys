import CoreGraphics

/// Preset zone grids, computed against a screen's visible frame (Cocoa
/// coordinates). Each returns tiles left-to-right, top-to-bottom.
enum ZoneLayout: String, CaseIterable, Identifiable {
    case halves, thirds, quarters, grid2x3

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .halves: return "Halves"
        case .thirds: return "Thirds"
        case .quarters: return "Quarters (2×2)"
        case .grid2x3: return "Grid (3×2)"
        }
    }

    func zones(in frame: CGRect) -> [CGRect] {
        let gap: CGFloat = 8
        switch self {
        case .halves: return Self.grid(cols: 2, rows: 1, in: frame, gap: gap)
        case .thirds: return Self.grid(cols: 3, rows: 1, in: frame, gap: gap)
        case .quarters: return Self.grid(cols: 2, rows: 2, in: frame, gap: gap)
        case .grid2x3: return Self.grid(cols: 3, rows: 2, in: frame, gap: gap)
        }
    }

    private static func grid(cols: Int, rows: Int, in frame: CGRect, gap: CGFloat) -> [CGRect] {
        let totalGapW = gap * CGFloat(cols - 1)
        let totalGapH = gap * CGFloat(rows - 1)
        let w = (frame.width - totalGapW) / CGFloat(cols)
        let h = (frame.height - totalGapH) / CGFloat(rows)
        var rects: [CGRect] = []
        for r in 0..<rows {
            for c in 0..<cols {
                let x = frame.minX + CGFloat(c) * (w + gap)
                // Row 0 should read as the TOP row visually; Cocoa Y grows upward.
                let y = frame.minY + frame.height - CGFloat(r + 1) * h - CGFloat(r) * gap
                rects.append(CGRect(x: x, y: y, width: w, height: h))
            }
        }
        return rects
    }
}
