import Foundation

protocol UpdatePlayTimeUseCaseProtocol: Sendable {
    func execute(gameID: UUID, duration: TimeInterval) throws
}

final class UpdatePlayTimeUseCase: UpdatePlayTimeUseCaseProtocol, @unchecked Sendable {
    private let repository: GameLibraryRepository

    init(repository: GameLibraryRepository) {
        self.repository = repository
    }

    func execute(gameID: UUID, duration: TimeInterval) throws {
        guard var game = try repository.loadGames().first(where: { $0.id == gameID }) else { return }
        game.totalPlayTime += max(0, duration)
        try repository.updateGame(game)
    }
}
