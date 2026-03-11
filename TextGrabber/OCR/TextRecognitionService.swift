import Vision
import AppKit

struct TextRecognitionService {
    static func recognizeText(in image: CGImage) async throws -> [String] {
        try await withCheckedThrowingContinuation { continuation in
            let request = VNRecognizeTextRequest { request, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }

                guard let observations = request.results as? [VNRecognizedTextObservation] else {
                    continuation.resume(returning: [])
                    return
                }

                // Sort by position: top to bottom, then left to right
                let sorted = observations.sorted { a, b in
                    let aY = 1.0 - a.boundingBox.origin.y
                    let bY = 1.0 - b.boundingBox.origin.y
                    if abs(aY - bY) > 0.01 {
                        return aY < bY
                    }
                    return a.boundingBox.origin.x < b.boundingBox.origin.x
                }

                let texts = sorted.compactMap { observation in
                    observation.topCandidates(1).first?.string
                }

                continuation.resume(returning: texts)
            }

            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true

            // Use user-configured languages or default to English
            let languages = UserDefaults.standard.stringArray(forKey: "recognitionLanguages") ?? ["en-US"]
            request.recognitionLanguages = languages

            let handler = VNImageRequestHandler(cgImage: image, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
}
