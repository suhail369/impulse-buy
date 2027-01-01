// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "PauseUI",
    defaultLocalization: "en",
    platforms: [.iOS("26.5")],
    products: [
        .library(name: "PauseUI", targets: ["PauseUI"]),
    ],
    dependencies: [
        .package(path: "../PauseKit"),
    ],
    targets: [
        .target(
            name: "PauseUI",
            dependencies: [.product(name: "PauseCore", package: "PauseKit")],
            resources: [.process("Resources")]
        ),
    ]
)
