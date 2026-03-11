import AppKit
import Carbon.HIToolbox

class GlobalHotKeyManager {
    private let action: () -> Void
    private var globalMonitor: Any?
    private var localMonitor: Any?

    // Default: Cmd+Shift+2
    private let keyCode: UInt16 = UInt16(kVK_ANSI_2)
    private let modifiers: NSEvent.ModifierFlags = [.command, .shift]

    init(action: @escaping () -> Void) {
        self.action = action
    }

    func register() {
        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
            self?.handleEvent(event)
        }

        localMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            if self?.isMatchingEvent(event) == true {
                self?.action()
                return nil
            }
            return event
        }
    }

    func unregister() {
        if let monitor = globalMonitor {
            NSEvent.removeMonitor(monitor)
            globalMonitor = nil
        }
        if let monitor = localMonitor {
            NSEvent.removeMonitor(monitor)
            localMonitor = nil
        }
    }

    private func handleEvent(_ event: NSEvent) {
        if isMatchingEvent(event) {
            action()
        }
    }

    private func isMatchingEvent(_ event: NSEvent) -> Bool {
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        return event.keyCode == keyCode && flags == modifiers
    }

    deinit {
        unregister()
    }
}
