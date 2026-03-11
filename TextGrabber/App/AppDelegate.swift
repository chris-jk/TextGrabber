import AppKit
import SwiftUI

@MainActor
class AppDelegate: NSObject, NSApplicationDelegate {
    let coordinator = SelectionCoordinator()
    private var hotKeyManager: GlobalHotKeyManager?
    private var onboardingWindow: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NotificationManager.setup()

        // Trigger a small test capture to force macOS to register the app for Screen Recording
        let _ = CGWindowListCreateImage(
            CGRect(x: 0, y: 0, width: 1, height: 1),
            .optionOnScreenOnly,
            kCGNullWindowID,
            []
        )

        hotKeyManager = GlobalHotKeyManager { [weak self] in
            self?.coordinator.startCapture()
        }
        hotKeyManager?.register()

        // Show onboarding only on first launch
        if !UserDefaults.standard.bool(forKey: "onboardingComplete") {
            showOnboarding()
        }
    }

    private func showOnboarding() {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 420, height: 400),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.title = "TextGrabber Setup"
        window.center()
        window.contentView = NSHostingView(rootView: OnboardingView())
        window.isReleasedWhenClosed = false
        window.level = .floating
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        onboardingWindow = window
    }
}
