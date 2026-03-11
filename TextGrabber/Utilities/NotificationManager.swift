import AppKit

struct NotificationManager {
    static func setup() {}
    private static var activeHUD: HUDWindow?

    static func show(title: String, message: String) {
        // Play sound
        NSSound(named: "Tink")?.play()

        // Show a floating HUD-style window
        let hud = HUDWindow(title: title, message: message)
        activeHUD = hud
        hud.show {
            activeHUD = nil
        }
    }
}

class HUDWindow {
    private var window: NSWindow?
    private let title: String
    private let message: String

    init(title: String, message: String) {
        self.title = title
        self.message = message
    }

    func show(onDismiss: (() -> Void)? = nil) {
        let padding: CGFloat = 16
        let maxWidth: CGFloat = 320

        let titleAttr: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 13, weight: .semibold),
            .foregroundColor: NSColor.white
        ]
        let msgAttr: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 11),
            .foregroundColor: NSColor.white.withAlphaComponent(0.85)
        ]

        let titleSize = (title as NSString).boundingRect(
            with: NSSize(width: maxWidth - padding * 2, height: 40),
            options: .usesLineFragmentOrigin,
            attributes: titleAttr
        )
        let msgSize = (message as NSString).boundingRect(
            with: NSSize(width: maxWidth - padding * 2, height: 60),
            options: .usesLineFragmentOrigin,
            attributes: msgAttr
        )

        let contentWidth = max(titleSize.width, msgSize.width) + padding * 2
        let contentHeight = titleSize.height + msgSize.height + padding * 2 + 4

        guard let screen = NSScreen.main else { return }
        let x = screen.frame.midX - contentWidth / 2
        let y = screen.visibleFrame.maxY - contentHeight - 20

        let win = NSWindow(
            contentRect: NSRect(x: x, y: y, width: contentWidth, height: contentHeight),
            styleMask: .borderless,
            backing: .buffered,
            defer: false
        )
        win.isOpaque = false
        win.backgroundColor = .clear
        win.level = .floating
        win.hasShadow = true
        win.ignoresMouseEvents = true
        win.collectionBehavior = [.canJoinAllSpaces, .stationary]

        let view = NSView(frame: NSRect(x: 0, y: 0, width: contentWidth, height: contentHeight))
        view.wantsLayer = true
        view.layer?.backgroundColor = NSColor.black.withAlphaComponent(0.8).cgColor
        view.layer?.cornerRadius = 10

        let titleLabel = NSTextField(labelWithString: title)
        titleLabel.font = .systemFont(ofSize: 13, weight: .semibold)
        titleLabel.textColor = .white
        titleLabel.frame = NSRect(x: padding, y: contentHeight - padding - titleSize.height, width: contentWidth - padding * 2, height: titleSize.height)
        view.addSubview(titleLabel)

        let msgLabel = NSTextField(labelWithString: message)
        msgLabel.font = .systemFont(ofSize: 11)
        msgLabel.textColor = .white.withAlphaComponent(0.85)
        msgLabel.lineBreakMode = .byTruncatingTail
        msgLabel.frame = NSRect(x: padding, y: padding, width: contentWidth - padding * 2, height: msgSize.height)
        view.addSubview(msgLabel)

        win.contentView = view
        win.orderFrontRegardless()

        self.window = win

        // Auto-dismiss after 2 seconds with fade
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
            NSAnimationContext.runAnimationGroup({ context in
                context.duration = 0.5
                self?.window?.animator().alphaValue = 0
            }, completionHandler: {
                self?.window?.orderOut(nil)
                self?.window = nil
                onDismiss?()
            })
        }
    }
}
