import SwiftUI

struct OnboardingView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var hasScreenRecording = PermissionsManager.hasScreenCaptureAccess
    @State private var hasAccessibility = PermissionsManager.hasAccessibilityAccess
    @State private var timer: Timer?
    @State private var secondsElapsed = 0

    var allGranted: Bool {
        hasScreenRecording && hasAccessibility
    }

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "text.viewfinder")
                .font(.system(size: 48))
                .foregroundStyle(.blue)

            Text("Welcome to TextGrabber")
                .font(.title.bold())

            Text("TextGrabber needs two permissions to work.\nGrant them below, then you're all set!")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)

            VStack(spacing: 12) {
                PermissionRow(
                    title: "Screen Recording",
                    description: "Capture text from your screen",
                    granted: hasScreenRecording,
                    action: {
                        PermissionsManager.requestScreenCaptureIfNeeded()
                        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture")!)
                    }
                )

                PermissionRow(
                    title: "Accessibility",
                    description: "Global keyboard shortcut (⌘⇧2)",
                    granted: hasAccessibility,
                    action: {
                        PermissionsManager.requestAccessibilityIfNeeded()
                    }
                )
            }
            .padding()
            .background(Color(nsColor: .controlBackgroundColor))
            .cornerRadius(10)

            if allGranted {
                Button("Get Started") {
                    UserDefaults.standard.set(true, forKey: "onboardingComplete")
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            } else {
                VStack(spacing: 8) {
                    Text("After granting permissions, you may need to restart the app.")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    HStack(spacing: 12) {
                        Button("I've Granted Permissions — Restart") {
                            UserDefaults.standard.set(true, forKey: "onboardingComplete")
                            let task = Process()
                            task.executableURL = URL(fileURLWithPath: "/usr/bin/open")
                            task.arguments = ["-n", Bundle.main.bundlePath]
                            try? task.run()
                            NSApp.terminate(nil)
                        }
                        .buttonStyle(.borderedProminent)

                        Button("Skip for Now") {
                            UserDefaults.standard.set(true, forKey: "onboardingComplete")
                            dismiss()
                        }
                        .buttonStyle(.bordered)
                    }
                }
            }
        }
        .padding(30)
        .frame(width: 420)
        .onAppear {
            timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
                hasScreenRecording = PermissionsManager.hasScreenCaptureAccess
                hasAccessibility = PermissionsManager.hasAccessibilityAccess
                secondsElapsed += 1
            }
        }
        .onDisappear {
            timer?.invalidate()
        }
    }
}

struct PermissionRow: View {
    let title: String
    let description: String
    let granted: Bool
    let action: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Image(systemName: granted ? "checkmark.circle.fill" : "circle")
                        .foregroundColor(granted ? .green : .secondary)
                    Text(title)
                        .fontWeight(.medium)
                }
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.leading, 24)
            }

            Spacer()

            if !granted {
                Button("Grant") {
                    action()
                }
                .buttonStyle(.bordered)
            }
        }
    }
}
