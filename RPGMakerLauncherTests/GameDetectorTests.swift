import XCTest

#if canImport(RPGMakerLauncher)
@testable import RPGMakerLauncher
#else
@testable import RPGMakerLauncherCore
#endif

final class GameDetectorTests: XCTestCase {
    private let fileManager = FileManager.default

    func testDetectsIndexInsideWWW() throws {
        let root = try makeGame(files: ["www/index.html"])
        defer { try? fileManager.removeItem(at: root) }

        let game = try GameDetector().detectGame(in: root)

        XCTAssertEqual(game.launchIndexURL, root.appendingPathComponent("www/index.html"))
    }

    func testDetectsIndexAtRoot() throws {
        let root = try makeGame(files: ["index.html"])
        defer { try? fileManager.removeItem(at: root) }

        let game = try GameDetector().detectGame(in: root)

        XCTAssertEqual(game.launchIndexURL, root.appendingPathComponent("index.html"))
    }

    func testDetectsMV() throws {
        let root = try makeGame(files: ["index.html", "js/rpg_core.js", "js/rpg_managers.js"])
        defer { try? fileManager.removeItem(at: root) }

        XCTAssertEqual(try GameDetector().detectGame(in: root).engine, .mv)
    }

    func testDetectsMZ() throws {
        let root = try makeGame(files: ["www/index.html", "www/js/rmmz_core.js", "www/js/rmmz_managers.js"])
        defer { try? fileManager.removeItem(at: root) }

        XCTAssertEqual(try GameDetector().detectGame(in: root).engine, .mz)
    }

    func testThrowsWhenIndexIsMissing() throws {
        let root = try makeGame(files: ["js/rpg_core.js"])
        defer { try? fileManager.removeItem(at: root) }

        XCTAssertThrowsError(try GameDetector().detectGame(in: root)) { error in
            guard case LauncherError.indexNotFound = error else {
                return XCTFail("Expected indexNotFound, got \(error)")
            }
        }
    }

    private func makeGame(files: [String]) throws -> URL {
        let root = fileManager.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try fileManager.createDirectory(at: root, withIntermediateDirectories: true)
        for file in files {
            let url = root.appendingPathComponent(file)
            try fileManager.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try Data().write(to: url)
        }
        return root
    }
}
