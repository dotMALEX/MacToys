import AppKit

/// Fixed snap targets driven by keyboard shortcuts, independent of the
/// drag-overlay zone grid. Mirrors the familiar "Rectangle"-style keybinding
/// scheme (Ctrl+Option+Arrow for halves/maximize, +U/I/J/K for quarters).
enum SnapTarget {
    case leftHalf, rightHalf, maximize, center, topLeft, topRight, bottomLeft, bottomRight
}

enum WindowSnapper {
    static func snap(_ target: SnapTarget) {
        guard let window = AXWindowHelper.focusedWindow(),
              let currentAXFrame = AXWindowHelper.frame(of: window) else {
            return
        }

        let currentCocoaFrame = AXWindowHelper.convertAXRectToCocoa(currentAXFrame)
        let screen = NSScreen.screens.first { $0.frame.intersects(currentCocoaFrame) } ?? NSScreen.main
        guard let screen else { return }
        let visible = screen.visibleFrame

        let rect: CGRect
        switch target {
        case .leftHalf:
            rect = CGRect(x: visible.minX, y: visible.minY, width: visible.width / 2, height: visible.height)
        case .rightHalf:
            rect = CGRect(x: visible.midX, y: visible.minY, width: visible.width / 2, height: visible.height)
        case .maximize:
            rect = visible
        case .center:
            let w = visible.width * 0.7
            let h = visible.height * 0.8
            rect = CGRect(x: visible.midX - w / 2, y: visible.midY - h / 2, width: w, height: h)
        case .topLeft:
            rect = CGRect(x: visible.minX, y: visible.midY, width: visible.width / 2, height: visible.height / 2)
        case .topRight:
            rect = CGRect(x: visible.midX, y: visible.midY, width: visible.width / 2, height: visible.height / 2)
        case .bottomLeft:
            rect = CGRect(x: visible.minX, y: visible.minY, width: visible.width / 2, height: visible.height / 2)
        case .bottomRight:
            rect = CGRect(x: visible.midX, y: visible.minY, width: visible.width / 2, height: visible.height / 2)
        }

        if let axRect = AXWindowHelper.convertCocoaRectToAX(rect) {
            AXWindowHelper.setFrame(axRect, for: window)
        }
    }
}
