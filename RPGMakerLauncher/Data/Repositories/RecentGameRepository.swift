import Foundation

protocol RecentGameRepository {
    func loadGames() throws -> [RecentGame]
    @discardableResult func record(_ game: GameInfo, openedAt: Date) throws -> [RecentGame]
    func clear() throws
}

final class FileRecentGameRepository: RecentGameRepository {
    private let store: RecentGameStore

    init(store: RecentGameStore) {
        self.store = store
    }

    func loadGames() throws -> [RecentGame] {
        store.load()
    }

    @discardableResult
    func record(_ game: GameInfo, openedAt: Date = Date()) throws -> [RecentGame] {
        store.record(game, openedAt: openedAt)
    }

    func clear() throws {
        store.clear()
    }
}
