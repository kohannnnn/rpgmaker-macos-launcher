// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "RPGMakerLauncher",
    platforms: [.macOS(.v13)],
    products: [
        .library(name: "RPGMakerLauncherCore", targets: ["RPGMakerLauncherCore"])
    ],
    targets: [
        .target(
            name: "RPGMakerLauncherCore",
            path: "RPGMakerLauncher",
            exclude: [
                "App/ContentView.swift",
                "App/RPGMakerLauncherApp.swift"
            ]
        ),
        .testTarget(
            name: "RPGMakerLauncherCoreTests",
            dependencies: ["RPGMakerLauncherCore"],
            path: "RPGMakerLauncherTests"
        )
    ]
)
