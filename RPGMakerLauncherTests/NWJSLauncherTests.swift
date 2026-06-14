import XCTest

#if canImport(RPGMakerLauncher)
@testable import RPGMakerLauncher
#else
@testable import RPGMakerLauncherCore
#endif

final class NWJSLauncherTests: XCTestCase {
    func testPackageUsesRelativeMainAndLinksGameContents() throws {
        let launchPackages = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("日本語 Game \(UUID().uuidString)", isDirectory: true)
        let indexURL = root.appendingPathComponent("index.html")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        try Data().write(to: indexURL)
        try FileManager.default.createDirectory(
            at: root.appendingPathComponent("data", isDirectory: true),
            withIntermediateDirectories: true
        )
        defer { try? FileManager.default.removeItem(at: root) }
        let game = GameInfo(
            title: "テストゲーム",
            folderURL: root,
            launchIndexURL: indexURL,
            engine: .unknown
        )

        let packageURL = try NWJSLauncher(launchPackagesDirectory: launchPackages)
            .createLaunchPackage(game: game, settings: .defaults)
        defer { try? FileManager.default.removeItem(at: packageURL) }
        let data = try Data(contentsOf: packageURL.appendingPathComponent("package.json"))
        let object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])

        XCTAssertEqual(object["main"] as? String, "index.html")
        XCTAssertTrue(FileManager.default.fileExists(atPath: packageURL.appendingPathComponent("index.html").path))
        XCTAssertTrue(FileManager.default.fileExists(atPath: packageURL.appendingPathComponent("data").path))
    }

    func testPackagePreservesExistingManifestSettings() throws {
        let launchPackages = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let indexURL = root.appendingPathComponent("www/index.html")
        try FileManager.default.createDirectory(at: indexURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data().write(to: indexURL)
        try Data(#"{"name":"original-game","chromium-args":"--enable-node-worker","window":{"frame":false}}"#.utf8)
            .write(to: root.appendingPathComponent("package.json"))
        defer { try? FileManager.default.removeItem(at: root) }

        let game = GameInfo(
            title: "Game",
            folderURL: root,
            launchIndexURL: indexURL,
            engine: .mz
        )
        let packageURL = try NWJSLauncher(launchPackagesDirectory: launchPackages)
            .createLaunchPackage(game: game, settings: .defaults)
        defer { try? FileManager.default.removeItem(at: packageURL) }
        let data = try Data(contentsOf: packageURL.appendingPathComponent("package.json"))
        let object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        let window = try XCTUnwrap(object["window"] as? [String: Any])

        XCTAssertEqual(object["name"] as? String, "original-game")
        XCTAssertEqual(object["chromium-args"] as? String, "--enable-node-worker")
        XCTAssertEqual(object["main"] as? String, "www/index.html")
        XCTAssertEqual(window["frame"] as? Bool, false)
        XCTAssertEqual(window["width"] as? Int, 1280)
    }

    func testPackageReplacesEmptyMVName() throws {
        let launchPackages = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        let indexURL = root.appendingPathComponent("www/index.html")
        try FileManager.default.createDirectory(
            at: indexURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try Data().write(to: indexURL)
        try Data(#"{"name":"","main":"www/index.html","window":{"width":816,"height":624}}"#.utf8)
            .write(to: root.appendingPathComponent("package.json"))
        defer { try? FileManager.default.removeItem(at: root) }

        let game = GameInfo(
            title: "MV Game",
            folderURL: root,
            launchIndexURL: indexURL,
            engine: .mv
        )
        let packageURL = try NWJSLauncher(launchPackagesDirectory: launchPackages)
            .createLaunchPackage(game: game, settings: .defaults)
        defer { try? FileManager.default.removeItem(at: packageURL) }
        let data = try Data(contentsOf: packageURL.appendingPathComponent("package.json"))
        let object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])

        XCTAssertEqual(object["name"] as? String, "rpg-maker-game")
        XCTAssertEqual(object["main"] as? String, "www/index.html")
    }

    func testRuntimeLocatorUsesDevelopmentRoot() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let runtime = root.appendingPathComponent("Runtime/nwjs/nwjs.app", isDirectory: true)
        try FileManager.default.createDirectory(at: runtime, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }

        let locator = NWJSRuntimeLocator(
            bundle: Bundle(for: Self.self),
            currentDirectoryURL: URL(fileURLWithPath: "/"),
            developmentRootURL: root
        )

        XCTAssertEqual(locator.locateRuntime(customPath: nil), runtime)
    }

    func testDefaultLaunchDirectoryAvoidsPrivateVar() {
        XCTAssertFalse(AppPaths.launchPackagesDirectory.path.hasPrefix("/private/var"))
        XCTAssertTrue(AppPaths.launchPackagesDirectory.path.contains("Application Support"))
    }

    func testRuntimeArgumentsSuppressNonFatalEmbeddedAppWarning() {
        let packageURL = URL(fileURLWithPath: "/tmp/Game Package", isDirectory: true)

        XCTAssertEqual(
            NWJSLauncher().runtimeArguments(for: packageURL),
            ["--log-level=3", "/tmp/Game Package"]
        )
    }
}
