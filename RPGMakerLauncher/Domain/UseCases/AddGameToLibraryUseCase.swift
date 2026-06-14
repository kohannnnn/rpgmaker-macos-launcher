protocol AddGameToLibraryUseCaseProtocol {
    func execute(_ info: GameInfo) throws -> LibraryGame
}

final class AddGameToLibraryUseCase: AddGameToLibraryUseCaseProtocol {
    private let repository: GameLibraryRepository
    private let thumbnailRepository: ThumbnailRepository

    init(repository: GameLibraryRepository, thumbnailRepository: ThumbnailRepository) {
        self.repository = repository
        self.thumbnailRepository = thumbnailRepository
    }

    func execute(_ info: GameInfo) throws -> LibraryGame {
        if var existing = try repository.loadGames().first(where: {
            $0.folderURL.normalizedFilePath == info.folderURL.normalizedFilePath
        }) {
            existing.launchIndexURL = info.launchIndexURL
            existing.engine = info.engine
            try repository.updateGame(existing)
            return existing
        }

        var game = LibraryGame(gameInfo: info)
        if let suggested = thumbnailRepository.suggestedThumbnail(for: info) {
            game.thumbnailURL = try? thumbnailRepository.importThumbnail(from: suggested, for: game)
        }
        try repository.addGame(game)
        return game
    }
}
