// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "MacToys",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "MacToys",
            path: "Sources/MacToys"
        )
    ]
)
