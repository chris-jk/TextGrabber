import Vision

struct BarcodeDetectionService {
    static func detectBarcodes(in image: CGImage) async throws -> [String] {
        try await withCheckedThrowingContinuation { continuation in
            let request = VNDetectBarcodesRequest { request, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }

                guard let results = request.results as? [VNBarcodeObservation] else {
                    continuation.resume(returning: [])
                    return
                }

                let payloads = results.compactMap { $0.payloadStringValue }
                continuation.resume(returning: payloads)
            }

            request.symbologies = [
                .qr, .ean13, .ean8, .code128, .code39,
                .upce, .pdf417, .aztec, .dataMatrix
            ]

            let handler = VNImageRequestHandler(cgImage: image, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
}
