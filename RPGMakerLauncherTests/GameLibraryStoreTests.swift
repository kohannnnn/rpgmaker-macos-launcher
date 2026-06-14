import XCTest

#if canImport(RPGMakerLauncher)
@testable import RPGMakerLauncher
#else
@testable import RPGMakerLauncherCore
#endif

final class GameLibraryStoreTests: XCTestCase {
    func testSavesAndLoadsLibraryMetadata() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        let libraryURL = root.appendingPathComponent("GameLibrary.json")
        defer { try? FileManager.default.removeItem(at: root) }

        let game = LibraryGame(
            title: "Library Game",
            folderURL: root.appendingPathComponent("Game"),
            launchIndexURL: root.appendingPathComponent("Game/index.html"),
            engine: .mz,
            lastPlayedAt: Date(timeIntervalSince1970: 1000),
            totalPlayTime: 3600,
            launchCount: 4,
            note: "お気に入り",
            tags: ["RPG", "長編"]
        )
        let store = try GameLibraryStore(
            libraryURL: libraryURL,
            legacyStore: RecentGameStore(
                userDefaults: XCTUnwrap(UserDefaults(suiteName: UUID().uuidString)),
                key: "legacy"
            )
        )

        try store.save([game])
        let loaded = store.load()

        XCTAssertEqual(loaded, [game])
    }

    func testMigratesLegacyRecentGames() throws {
        let suiteName = UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        let libraryURL = root.appendingPathComponent("GameLibrary.json")
        defer { try? FileManager.default.removeItem(at: root) }

        let recentStore = RecentGameStore(userDefaults: defaults, key: "recent")
        let info = GameInfo(
            title: "Legacy Game",
            folderURL: root.appendingPathComponent("Legacy"),
            launchIndexURL: root.appendingPathComponent("Legacy/index.html"),
            engine: .mv
        )
        recentStore.record(info, openedAt: Date(timeIntervalSince1970: 2000))
        let store = GameLibraryStore(
            libraryURL: libraryURL,
            legacyStore: recentStore
        )

        let migrated = store.load()

        XCTAssertEqual(migrated.count, 1)
        XCTAssertEqual(migrated[0].title, "Legacy Game")
        XCTAssertEqual(migrated[0].engine, .mv)
        XCTAssertEqual(migrated[0].launchCount, 1)
        XCTAssertEqual(migrated[0].lastPlayedAt, Date(timeIntervalSince1970: 2000))
        XCTAssertTrue(FileManager.default.fileExists(atPath: libraryURL.path))
    }

    func testPlayTimeFormatting() {
        XCTAssertEqual(PlayTimeFormatter.string(from: 0), "0分")
        XCTAssertEqual(PlayTimeFormatter.string(from: 15), "1分未満")
        XCTAssertEqual(PlayTimeFormatter.string(from: 900), "15分")
        XCTAssertEqual(PlayTimeFormatter.string(from: 5460), "1時間 31分")
    }
}
