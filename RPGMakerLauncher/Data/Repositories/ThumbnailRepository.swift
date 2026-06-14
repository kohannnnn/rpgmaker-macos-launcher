import Foundation

protocol ThumbnailRepository {
    var encryptedImageExtensions: [String] { get }
    func importThumbnail(from sourceURL: URL, for game: LibraryGame) throws -> URL
    func suggestedThumbnail(for game: GameInfo) -> URL?
    func removeThumbnail(for gameID: UUID) throws
}

final class FileThumbnailRepository: ThumbnailRepository {
    private let store: ThumbnailStore

    init(store: ThumbnailStore) {
        self.store = store
    }

    var encryptedImageExtensions: [String] {
        ThumbnailStore.encryptedImageExtensions
    }

    func importThumbnail(from sourceURL: URL, for game: LibraryGame) throws -> URL {
        try store.importThumbnail(from: sourceURL, for: game)
    }

    func suggestedThumbnail(for game: GameInfo) -> URL? {
        store.suggestedThumbnail(for: game)
    }

    func removeThumbnail(for gameID: UUID) throws {
        try store.removeThumbnail(for: gameID)
    }
}
