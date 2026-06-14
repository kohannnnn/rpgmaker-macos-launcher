import Foundation

final class UpdateGameMetadataUseCase {
    private let repository: GameLibraryRepository

    init(repository: GameLibraryRepository) {
        self.repository = repository
    }

    func execute(game: LibraryGame, title: String, note: String, tags: [String]) throws -> LibraryGame {
        var updated = game
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        updated.title = trimmedTitle.isEmpty ? game.folderURL.lastPathComponent : trimmedTitle
        updated.note = note
        updated.tags = normalizedTags(tags)
        try repository.updateGame(updated)
        return updated
    }

    private func normalizedTags(_ tags: [String]) -> [String] {
        var seen = Set<String>()
        return tags.compactMap { rawTag in
            let tag = rawTag.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !tag.isEmpty else { return nil }
            guard seen.insert(tag.lowercased()).inserted else { return nil }
            return tag
        }
    }
}
