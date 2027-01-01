// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "PauseKit",
    platforms: [.iOS("26.5"), .macOS("26.0")],
    products: [
        .library(name: "PauseCore", targets: ["PauseCore"]),
    ],
    targets: [
        .target(name: "PauseCore"),
        .testTarget(name: "PauseCoreTests", dependencies: ["PauseCore"]),
    ]
)
