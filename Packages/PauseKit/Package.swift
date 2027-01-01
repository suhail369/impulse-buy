// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "PauseKit",
    defaultLocalization: "en",
    platforms: [.iOS("26.5"), .macOS("26.0")],
    products: [
        .library(name: "PauseCore", targets: ["PauseCore"]),
        .library(name: "PauseStore", targets: ["PauseStore"]),
        .library(name: "PauseLearn", targets: ["PauseLearn"]),
    ],
    targets: [
        .target(name: "PauseCore", resources: [.process("Resources")]),
        .target(name: "PauseStore", dependencies: ["PauseCore"], resources: [.process("Resources")]),
        .target(name: "PauseLearn", resources: [.process("Resources")]),
        .testTarget(name: "PauseCoreTests", dependencies: ["PauseCore"]),
        .testTarget(name: "PauseStoreTests", dependencies: ["PauseStore", "PauseCore"]),
        .testTarget(name: "PauseLearnTests", dependencies: ["PauseLearn"]),
    ]
)
