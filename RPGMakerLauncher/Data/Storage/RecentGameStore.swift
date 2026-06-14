import Foundation

final class RecentGameStore {
    private let userDefaults: UserDefaults
    private let key: String
    private let maximumCount: Int

    init(
        userDefaults: UserDefaults = .standard,
        key: String = "recentGames",
        maximumCount: Int = 10
    ) {
        self.userDefaults = userDefaults
        self.key = key
        self.maximumCount = maximumCount
    }

    func load() -> [RecentGame] {
        guard let data = userDefaults.data(forKey: key),
              let games = try? JSONDecoder().decode([RecentGame].self, from: data)
        else {
            return []
        }
        return games.sorted { $0.lastOpenedAt > $1.lastOpenedAt }.prefix(maximumCount).map(\.self)
    }

    @discardableResult
    func record(_ game: GameInfo, openedAt: Date = Date()) -> [RecentGame] {
        var games = load()
        let matchingIndex = games.firstIndex { $0.folderURL.normalizedFilePath == game.folderURL.normalizedFilePath }
        let id = matchingIndex.map { games[$0].id } ?? UUID()
        if let matchingIndex {
            games.remove(at: matchingIndex)
        }
        games.insert(
            RecentGame(
                id: id,
                title: game.title,
                folderURL: game.folderURL,
                launchIndexURL: game.launchIndexURL,
                engine: game.engine,
                lastOpenedAt: openedAt
            ),
            at: 0
        )
        games = Array(games.prefix(maximumCount))
        save(games)
        return games
    }

    func clear() {
        userDefaults.removeObject(forKey: key)
    }

    private func save(_ games: [RecentGame]) {
        guard let data = try? JSONEncoder().encode(games) else { return }
        userDefaults.set(data, forKey: key)
    }
}
