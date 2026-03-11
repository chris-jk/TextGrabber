import AppKit

struct PermissionsManager {
    static var hasScreenCaptureAccess: Bool {
        CGPreflightScreenCaptureAccess()
    }

    static var hasAccessibilityAccess: Bool {
        AXIsProcessTrusted()
    }

    static func requestScreenCaptureIfNeeded() {
        if !hasScreenCaptureAccess {
            CGRequestScreenCaptureAccess()
        }
    }

    static func requestAccessibilityIfNeeded() {
        if !hasAccessibilityAccess {
            let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue(): true] as CFDictionary
            AXIsProcessTrustedWithOptions(options)
        }
    }
}
