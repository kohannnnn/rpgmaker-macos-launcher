import Foundation

final class ImportThumbnailUseCase {
    private let thumbnailRepository: ThumbnailRepository
    private let gameLibraryRepository: GameLibraryRepository

    init(
        thumbnailRepository: ThumbnailRepository,
        gameLibraryRepository: GameLibraryRepository
    ) {
        self.thumbnailRepository = thumbnailRepository
        self.gameLibraryRepository = gameLibraryRepository
    }

    var encryptedImageExtensions: [String] {
        thumbnailRepository.encryptedImageExtensions
    }

    func execute(sourceURL: URL, game: LibraryGame) throws -> LibraryGame {
        var updated = game
        updated.thumbnailURL = try thumbnailRepository.importThumbnail(from: sourceURL, for: game)
        try gameLibraryRepository.updateGame(updated)
        return updated
    }
}
