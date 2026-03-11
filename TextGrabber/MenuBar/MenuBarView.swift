import SwiftUI

struct MenuBarView: View {
    @EnvironmentObject var coordinator: SelectionCoordinator

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Button("Capture Text (⌘⇧2)") {
                coordinator.startCapture()
            }
            .keyboardShortcut("2", modifiers: [.command, .shift])

            Divider()

            if let lastResult = coordinator.lastResult {
                Text(lastResult.prefix(200))
                    .font(.system(.caption, design: .monospaced))
                    .lineLimit(6)
                    .padding(6)
                    .frame(maxWidth: 280, alignment: .leading)
                    .background(Color(nsColor: .controlBackgroundColor))
                    .cornerRadius(4)

                Button("Copy Again") {
                    ClipboardManager.copy(lastResult)
                }

                if coordinator.isSpeaking {
                    Button("Stop Speaking") {
                        coordinator.stopSpeaking()
                    }
                } else {
                    Button("Speak Text") {
                        coordinator.speakLastResult()
                    }
                }

                Divider()
            }

            if !coordinator.history.isEmpty {
                Menu("History") {
                    ForEach(coordinator.history.indices, id: \.self) { i in
                        Button(String(coordinator.history[i].prefix(60))) {
                            ClipboardManager.copy(coordinator.history[i])
                        }
                    }
                    Divider()
                    Button("Clear History") {
                        coordinator.clearHistory()
                    }
                }
                Divider()
            }

            SettingsLink {
                Text("Preferences...")
            }

            Divider()

            Button("Quit TextGrabber") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }
        .padding(4)
    }
}
