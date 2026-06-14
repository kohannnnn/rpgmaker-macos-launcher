import Foundation

struct LibraryState {
    var games: [LibraryGame] = []
    var selectedGameID: UUID?
    var filter: LibraryFilter = .all
    var searchText = ""
    var sortOption: LibrarySortOption = .recentlyPlayed
    var isLoading = false
    var isLaunching = false
    var errorMessage: String?

    var selectedGame: LibraryGame? {
        guard let selectedGameID else { return nil }
        return games.first { $0.id == selectedGameID }
    }

    var allTags: [String] {
        Array(Set(games.flatMap(\.tags))).sorted {
            $0.localizedStandardCompare($1) == .orderedAscending
        }
    }

    var displayedGames: [LibraryGame] {
        games
            .filter { matchesFilter($0) && matchesSearch($0) }
            .sorted(by: sortPredicate)
    }

    private func matchesFilter(_ game: LibraryGame) -> Bool {
        switch filter {
        case .all:
            true
        case .recent:
            game.lastPlayedAt != nil
        case .engine(let engine):
            game.engine == engine
        case .tag(let tag):
            game.tags.contains(tag)
        }
    }

    private func matchesSearch(_ game: LibraryGame) -> Bool {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return true }
        return game.title.localizedCaseInsensitiveContains(query)
            || game.folderURL.path.localizedCaseInsensitiveContains(query)
            || game.note.localizedCaseInsensitiveContains(query)
            || game.tags.contains { $0.localizedCaseInsensitiveContains(query) }
    }

    private func sortPredicate(_ lhs: LibraryGame, _ rhs: LibraryGame) -> Bool {
        switch sortOption {
        case .title:
            lhs.title.localizedStandardCompare(rhs.title) == .orderedAscending
        case .recentlyPlayed:
            (lhs.lastPlayedAt ?? .distantPast) > (rhs.lastPlayedAt ?? .distantPast)
        case .playTime:
            lhs.totalPlayTime > rhs.totalPlayTime
        case .launchCount:
            lhs.launchCount > rhs.launchCount
        case .dateAdded:
            lhs.addedAt > rhs.addedAt
        }
    }
}
