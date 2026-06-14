import Foundation

final class GameLibraryStore {
    private let fileManager: FileManager
    private let libraryURL: URL
    private let legacyStore: RecentGameStore

    init(
        fileManager: FileManager = .default,
        libraryURL: URL = AppPaths.gameLibraryURL,
        legacyStore: RecentGameStore = RecentGameStore()
    ) {
        self.fileManager = fileManager
        self.libraryURL = libraryURL
        self.legacyStore = legacyStore
    }

    func load() -> [LibraryGame] {
        if let data = try? Data(contentsOf: libraryURL),
           let games = try? JSONDecoder().decode([LibraryGame].self, from: data)
        {
            return games
        }

        let migrated = legacyStore.load().map {
            LibraryGame(
                id: $0.id,
                title: $0.title,
                folderURL: $0.folderURL,
                launchIndexURL: $0.launchIndexURL,
                engine: $0.engine,
                addedAt: $0.lastOpenedAt,
                lastPlayedAt: $0.lastOpenedAt,
                launchCount: 1
            )
        }
        if !migrated.isEmpty {
            try? save(migrated)
        }
        return migrated
    }

    func save(_ games: [LibraryGame]) throws {
        try fileManager.createDirectory(
            at: libraryURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        try encoder.encode(games).write(to: libraryURL, options: .atomic)
    }
}
