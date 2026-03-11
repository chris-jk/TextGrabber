// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TextGrabber",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "TextGrabber",
            path: "TextGrabber",
            resources: [
                .process("Assets.xcassets")
            ]
        )
    ]
)
