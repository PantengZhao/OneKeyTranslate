// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "OneKeyTranslate",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(name: "OneKeyTranslate", path: "Sources/OneKeyTranslate")
    ]
)
