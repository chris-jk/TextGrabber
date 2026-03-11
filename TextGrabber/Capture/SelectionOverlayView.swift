import AppKit

class SelectionOverlayView: NSView {
    var onSelectionComplete: ((CGRect) -> Void)?
    var onCancel: (() -> Void)?

    private var startPoint: NSPoint?
    private var currentRect: NSRect?
    private var isSelecting = false

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        addCursorRect(bounds, cursor: .crosshair)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func resetCursorRects() {
        addCursorRect(bounds, cursor: .crosshair)
    }

    override var acceptsFirstResponder: Bool { true }

    override func keyDown(with event: NSEvent) {
        if event.keyCode == 53 { // Escape
            onCancel?()
        }
    }

    override func mouseDown(with event: NSEvent) {
        startPoint = convert(event.locationInWindow, from: nil)
        isSelecting = true
        currentRect = nil
        needsDisplay = true
    }

    override func mouseDragged(with event: NSEvent) {
        guard let start = startPoint, isSelecting else { return }
        let current = convert(event.locationInWindow, from: nil)
        currentRect = rectFromPoints(start, current)
        needsDisplay = true
    }

    override func mouseUp(with event: NSEvent) {
        guard let start = startPoint, isSelecting else { return }
        let end = convert(event.locationInWindow, from: nil)
        isSelecting = false

        let selectionRect = rectFromPoints(start, end)
        guard selectionRect.width > 5 && selectionRect.height > 5 else {
            onCancel?()
            return
        }

        // Convert from view coordinates (bottom-left origin) to screen coordinates
        guard let screenFrame = window?.screen?.frame else { return }
        let screenRect = CGRect(
            x: screenFrame.origin.x + selectionRect.origin.x,
            y: screenFrame.origin.y + selectionRect.origin.y,
            width: selectionRect.width,
            height: selectionRect.height
        )

        // Convert to CGDisplay coordinates (top-left origin) for CGWindowListCreateImage
        let primaryHeight = NSScreen.screens.first?.frame.height ?? screenFrame.height
        let displayRect = CGRect(
            x: screenRect.origin.x,
            y: primaryHeight - screenRect.origin.y - screenRect.height,
            width: screenRect.width,
            height: screenRect.height
        )

        onSelectionComplete?(displayRect)
    }

    override func draw(_ dirtyRect: NSRect) {
        // Draw semi-transparent overlay
        NSColor.black.withAlphaComponent(0.3).setFill()
        bounds.fill()

        guard let selectionRect = currentRect else { return }

        // Clear the selected area
        NSColor.clear.setFill()
        selectionRect.fill(using: .copy)

        // Draw selection border
        let borderPath = NSBezierPath(rect: selectionRect)
        borderPath.lineWidth = 1.5
        NSColor.white.setStroke()
        borderPath.stroke()

        // Draw a subtle inner shadow
        let innerPath = NSBezierPath(rect: selectionRect.insetBy(dx: 1, dy: 1))
        innerPath.lineWidth = 0.5
        NSColor.white.withAlphaComponent(0.5).setStroke()
        innerPath.stroke()

        // Draw dimensions label
        let dimensionText = "\(Int(selectionRect.width)) × \(Int(selectionRect.height))"
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 11, weight: .medium),
            .foregroundColor: NSColor.white,
            .backgroundColor: NSColor.black.withAlphaComponent(0.7)
        ]
        let textSize = dimensionText.size(withAttributes: attrs)
        let textRect = CGRect(
            x: selectionRect.midX - textSize.width / 2,
            y: selectionRect.maxY + 4,
            width: textSize.width + 8,
            height: textSize.height + 4
        )

        NSColor.black.withAlphaComponent(0.7).setFill()
        let labelPath = NSBezierPath(roundedRect: textRect, xRadius: 3, yRadius: 3)
        labelPath.fill()

        dimensionText.draw(
            at: NSPoint(x: textRect.origin.x + 4, y: textRect.origin.y + 2),
            withAttributes: attrs
        )
    }

    private func rectFromPoints(_ p1: NSPoint, _ p2: NSPoint) -> NSRect {
        NSRect(
            x: min(p1.x, p2.x),
            y: min(p1.y, p2.y),
            width: abs(p2.x - p1.x),
            height: abs(p2.y - p1.y)
        )
    }
}
