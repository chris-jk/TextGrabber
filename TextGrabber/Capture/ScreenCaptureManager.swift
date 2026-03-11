import AppKit

struct ScreenCaptureManager {
    /// Capture a region of the screen in global display coordinates (top-left origin)
    static func captureRegion(_ rect: CGRect) -> CGImage? {
        CGWindowListCreateImage(
            rect,
            .optionOnScreenOnly,
            kCGNullWindowID,
            [.bestResolution, .boundsIgnoreFraming]
        )
    }
}
