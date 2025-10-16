// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "HarmoniQ",
    platforms: [
        .iOS(.v15),
        .macOS(.v12),
        .watchOS(.v8),
        .tvOS(.v15)
    ],
    products: [
        .library(
            name: "HarmoniQ",
            targets: ["HarmoniQ"]
        )
    ],
    targets: [
        .target(
            name: "HarmoniQ",
            dependencies: [],
            swiftSettings: [
                .enableExperimentalConcurrency,
                .strictConcurrency(self: true, crossModule: true)
            ]
        )
    ]
)
