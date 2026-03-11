import AppKit

class SelectionOverlayWindow: NSWindow {
    var onSelectionComplete: ((CGRect) -> Void)?
    var onCancel: (() -> Void)?

    init(screen: NSScreen) {
        super.init(
            contentRect: screen.frame,
            styleMask: .borderless,
            backing: .buffered,
            defer: false
        )

        level = .screenSaver
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        ignoresMouseEvents = false
        acceptsMouseMovedEvents = true
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

        setFrame(screen.frame, display: true)

        let overlayView = SelectionOverlayView(frame: NSRect(origin: .zero, size: screen.frame.size))
        overlayView.onSelectionComplete = { [weak self] rect in
            self?.onSelectionComplete?(rect)
        }
        overlayView.onCancel = { [weak self] in
            self?.onCancel?()
        }
        contentView = overlayView
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}
