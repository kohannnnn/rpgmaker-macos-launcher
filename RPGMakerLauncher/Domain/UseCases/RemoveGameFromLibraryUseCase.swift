import Foundation

protocol RemoveGameFromLibraryUseCaseProtocol {
    func execute(id: UUID) throws
}

final class RemoveGameFromLibraryUseCase: RemoveGameFromLibraryUseCaseProtocol {
    private let repository: GameLibraryRepository
    private let thumbnailRepository: ThumbnailRepository

    init(repository: GameLibraryRepository, thumbnailRepository: ThumbnailRepository) {
        self.repository = repository
        self.thumbnailRepository = thumbnailRepository
    }

    func execute(id: UUID) throws {
        try thumbnailRepository.removeThumbnail(for: id)
        try repository.removeGame(id: id)
    }
}
