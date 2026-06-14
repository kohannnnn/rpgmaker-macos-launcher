import Foundation

protocol GameLibraryRepository {
    func loadGames() throws -> [LibraryGame]
    func saveGames(_ games: [LibraryGame]) throws
    func addGame(_ game: LibraryGame) throws
    func removeGame(id: UUID) throws
    func updateGame(_ game: LibraryGame) throws
}

final class FileGameLibraryRepository: GameLibraryRepository {
    private let store: GameLibraryStore

    init(store: GameLibraryStore) {
        self.store = store
    }

    func loadGames() throws -> [LibraryGame] {
        store.load()
    }

    func saveGames(_ games: [LibraryGame]) throws {
        try store.save(games)
    }

    func addGame(_ game: LibraryGame) throws {
        var games = store.load()
        games.removeAll {
            $0.id == game.id || $0.folderURL.normalizedFilePath == game.folderURL.normalizedFilePath
        }
        games.insert(game, at: 0)
        try store.save(games)
    }

    func removeGame(id: UUID) throws {
        var games = store.load()
        games.removeAll { $0.id == id }
        try store.save(games)
    }

    func updateGame(_ game: LibraryGame) throws {
        var games = store.load()
        if let index = games.firstIndex(where: { $0.id == game.id }) {
            games[index] = game
        } else {
            games.insert(game, at: 0)
        }
        try store.save(games)
    }
}
