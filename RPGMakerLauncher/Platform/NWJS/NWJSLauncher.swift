import Foundation

protocol GameLaunching {
    func launch(
        game: GameInfo,
        settings: LaunchSettings,
        onTermination: (@Sendable (TimeInterval) -> Void)?
    ) throws
}

final class NWJSLauncher: GameLaunching {
    private let fileManager: FileManager
    private let runtimeLocator: NWJSRuntimeLocator
    private let packageBuilder: NWJSPackageBuilder

    init(
        fileManager: FileManager = .default,
        runtimeLocator: NWJSRuntimeLocator = NWJSRuntimeLocator(),
        packageBuilder: NWJSPackageBuilder? = nil,
        launchPackagesDirectory: URL = AppPaths.launchPackagesDirectory
    ) {
        self.fileManager = fileManager
        self.runtimeLocator = runtimeLocator
        self.packageBuilder = packageBuilder ?? NWJSPackageBuilder(
            fileManager: fileManager,
            launchPackagesDirectory: launchPackagesDirectory
        )
    }

    func launch(
        game: GameInfo,
        settings: LaunchSettings,
        onTermination: (@Sendable (TimeInterval) -> Void)? = nil
    ) throws {
        guard settings.windowWidth > 0, settings.windowHeight > 0 else {
            throw LauncherError.invalidWindowSize
        }

        guard let runtimeURL = runtimeLocator.locateRuntime(customPath: settings.customNWJSPath) else {
            throw LauncherError.runtimeNotFound
        }

        let executableURL = runtimeURL.appendingPathComponent("Contents/MacOS/nwjs", isDirectory: false)
        guard fileManager.isExecutableFile(atPath: executableURL.path) else {
            throw LauncherError.runtimeExecutableNotFound(executableURL)
        }

        let packageDirectory = try createLaunchPackage(game: game, settings: settings)
        let startedAt = Date()
        let process = Process()
        process.executableURL = executableURL
        process.arguments = runtimeArguments(for: packageDirectory)
        process.terminationHandler = { _ in
            try? FileManager().removeItem(at: packageDirectory)
            onTermination?(Date().timeIntervalSince(startedAt))
        }

        do {
            try process.run()
        } catch {
            try? fileManager.removeItem(at: packageDirectory)
            throw LauncherError.launchFailed(error)
        }
    }

    func createLaunchPackage(game: GameInfo, settings: LaunchSettings) throws -> URL {
        try packageBuilder.buildLaunchPackage(game: game, settings: settings)
    }

    func runtimeArguments(for packageDirectory: URL) -> [String] {
        // Generic macOS NW.js builds log a harmless missing embedded app.nw error
        // before loading the external package. Keep fatal diagnostics visible.
        ["--log-level=3", packageDirectory.path]
    }
}
