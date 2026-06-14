protocol LoadRecentGamesUseCaseProtocol {
    func execute() throws -> [RecentGame]
}

protocol ClearRecentGamesUseCaseProtocol {
    func execute() throws
}

final class LoadRecentGamesUseCase: LoadRecentGamesUseCaseProtocol {
    private let repository: RecentGameRepository

    init(repository: RecentGameRepository) {
        self.repository = repository
    }

    func execute() throws -> [RecentGame] {
        try repository.loadGames()
    }
}

final class ClearRecentGamesUseCase: ClearRecentGamesUseCaseProtocol {
    private let repository: RecentGameRepository

    init(repository: RecentGameRepository) {
        self.repository = repository
    }

    func execute() throws {
        try repository.clear()
    }
}
