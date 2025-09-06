// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "terminal-notifier",
    platforms: [
        .macOS(.v11)
    ],
    products: [
        .executable(
            name: "terminal-notifier",
            targets: ["terminal-notifier"]
        ),
        .library(
            name: "TerminalNotifierCore",
            targets: ["TerminalNotifierCore"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-argument-parser", from: "1.3.0")
    ],
    targets: [
        .executableTarget(
            name: "terminal-notifier",
            dependencies: [
                "TerminalNotifierCore",
                .product(name: "ArgumentParser", package: "swift-argument-parser")
            ],
            path: "Sources/TerminalNotifier",
            resources: [
                .copy("../../Resources/Info.plist")
            ]
        ),
        .target(
            name: "TerminalNotifierCore",
            dependencies: [],
            path: "Sources/TerminalNotifierCore"
        ),
        .testTarget(
            name: "TerminalNotifierTests",
            dependencies: ["TerminalNotifierCore"],
            path: "Tests/TerminalNotifierTests"
        )
    ]
)