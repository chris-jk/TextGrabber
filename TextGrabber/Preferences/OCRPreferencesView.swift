import SwiftUI
import Vision

struct OCRPreferencesView: View {
    @AppStorage("recognitionLevel") private var recognitionLevel = "accurate"
    @AppStorage("useLanguageCorrection") private var useLanguageCorrection = true

    private var availableLanguages: [String] {
        let request = VNRecognizeTextRequest()
        return (try? request.supportedRecognitionLanguages()) ?? ["en-US"]
    }

    var body: some View {
        Form {
            Section {
                Picker("Recognition level:", selection: $recognitionLevel) {
                    Text("Accurate (slower)").tag("accurate")
                    Text("Fast").tag("fast")
                }

                Toggle("Use language correction", isOn: $useLanguageCorrection)
            }

            Section("Supported Languages") {
                Text(availableLanguages.joined(separator: ", "))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .formStyle(.grouped)
        .padding()
    }
}
