import SwiftUI

@main
struct TextGrabberApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        MenuBarExtra("TextGrabber", systemImage: "text.viewfinder") {
            MenuBarView()
                .environmentObject(appDelegate.coordinator)
        }
        Settings {
            PreferencesView()
        }
    }
}
