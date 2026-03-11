import SwiftUI
import ServiceManagement

struct GeneralPreferencesView: View {
    @AppStorage("launchAtLogin") private var launchAtLogin = false
    @AppStorage("showNotifications") private var showNotifications = true
    @AppStorage("playCaptureSound") private var playCaptureSound = true

    var body: some View {
        Form {
            Section {
                Toggle("Launch at login", isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { _, newValue in
                        do {
                            if newValue {
                                try SMAppService.mainApp.register()
                            } else {
                                try SMAppService.mainApp.unregister()
                            }
                        } catch {
                            print("Launch at login error: \(error)")
                        }
                    }

                Toggle("Show notifications after capture", isOn: $showNotifications)
                Toggle("Play sound on capture", isOn: $playCaptureSound)
            }

            Section {
                HStack {
                    Text("Capture shortcut:")
                    Text("⌘⇧2")
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color(nsColor: .controlBackgroundColor))
                        .cornerRadius(4)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(Color(nsColor: .separatorColor), lineWidth: 0.5)
                        )
                }
            }

            Section {
                HStack {
                    Text("Screen Recording:")
                    Circle()
                        .fill(PermissionsManager.hasScreenCaptureAccess ? .green : .red)
                        .frame(width: 8, height: 8)
                    Text(PermissionsManager.hasScreenCaptureAccess ? "Granted" : "Required")
                        .foregroundColor(.secondary)
                }
                HStack {
                    Text("Accessibility:")
                    Circle()
                        .fill(PermissionsManager.hasAccessibilityAccess ? .green : .red)
                        .frame(width: 8, height: 8)
                    Text(PermissionsManager.hasAccessibilityAccess ? "Granted" : "Required")
                        .foregroundColor(.secondary)
                }
            }
        }
        .formStyle(.grouped)
        .padding()
    }
}
