import AppKit
import Combine

@MainActor
class SelectionCoordinator: ObservableObject {
    @Published var lastResult: String?
    @Published var isSpeaking = false
    @Published var history: [String] = []

    private var overlayWindows: [SelectionOverlayWindow] = []
    private let ttsService = TextToSpeechService()
    private let maxHistory = 20

    func startCapture() {
        NSLog("[TextGrabber] startCapture called")
        dismissOverlay()

        for screen in NSScreen.screens {
            let window = SelectionOverlayWindow(screen: screen)
            window.onSelectionComplete = { [weak self] rect in
                NSLog("[TextGrabber] Selection complete: %@", rect.debugDescription)
                Task { @MainActor in
                    self?.dismissOverlay()
                    self?.performCapture(rect: rect)
                }
            }
            window.onCancel = { [weak self] in
                NSLog("[TextGrabber] Selection cancelled")
                Task { @MainActor in
                    self?.dismissOverlay()
                }
            }
            window.makeKeyAndOrderFront(nil)
            overlayWindows.append(window)
        }

        NSApp.activate(ignoringOtherApps: true)
        overlayWindows.first?.makeKey()
    }

    private func dismissOverlay() {
        for window in overlayWindows {
            window.orderOut(nil)
        }
        overlayWindows.removeAll()
    }

    private func performCapture(rect: CGRect) {
        NSLog("[TextGrabber] performCapture rect: %@", rect.debugDescription)
        NSLog("[TextGrabber] Screen recording access: %d", PermissionsManager.hasScreenCaptureAccess ? 1 : 0)

        guard let image = ScreenCaptureManager.captureRegion(rect) else {
            NSLog("[TextGrabber] FAILED to capture screen region")
            showNotification(title: "TextGrabber", message: "Failed to capture. Grant Screen Recording permission in System Settings.")
            return
        }

        NSLog("[TextGrabber] Captured image: %dx%d", image.width, image.height)

        Task {
            var parts: [String] = []

            do {
                let texts = try await TextRecognitionService.recognizeText(in: image)
                NSLog("[TextGrabber] OCR found %d text blocks", texts.count)
                for (i, t) in texts.enumerated() {
                    NSLog("[TextGrabber] OCR[%d]: %@", i, t)
                }
                if !texts.isEmpty {
                    parts.append(texts.joined(separator: "\n"))
                }
            } catch {
                NSLog("[TextGrabber] OCR error: %@", error.localizedDescription)
            }

            do {
                let barcodes = try await BarcodeDetectionService.detectBarcodes(in: image)
                NSLog("[TextGrabber] Found %d barcodes", barcodes.count)
                if !barcodes.isEmpty {
                    parts.append(contentsOf: barcodes)
                }
            } catch {
                NSLog("[TextGrabber] Barcode error: %@", error.localizedDescription)
            }

            let combined = parts.joined(separator: "\n")

            if combined.isEmpty {
                NSLog("[TextGrabber] No text or codes detected")
                showNotification(title: "TextGrabber", message: "No text or codes detected.")
            } else {
                ClipboardManager.copy(combined)
                lastResult = combined
                history.insert(combined, at: 0)
                if history.count > maxHistory {
                    history.removeLast()
                }
                NSLog("[TextGrabber] Copied to clipboard: %@", String(combined.prefix(200)))
                showNotification(title: "Text Copied!", message: String(combined.prefix(80)))
            }
        }
    }

    func speakLastResult() {
        guard let text = lastResult else { return }
        isSpeaking = true
        ttsService.speak(text) { [weak self] in
            Task { @MainActor in
                self?.isSpeaking = false
            }
        }
    }

    func stopSpeaking() {
        ttsService.stop()
        isSpeaking = false
    }

    func clearHistory() {
        history.removeAll()
        lastResult = nil
    }

    private func showNotification(title: String, message: String) {
        NotificationManager.show(title: title, message: message)
    }
}
