protocol LoadLibraryGamesUseCaseProtocol {
    func execute() throws -> [LibraryGame]
}

final class LoadLibraryGamesUseCase: LoadLibraryGamesUseCaseProtocol {
    private let repository: GameLibraryRepository

    init(repository: GameLibraryRepository) {
        self.repository = repository
    }

    func execute() throws -> [LibraryGame] {
        try repository.loadGames()
    }
}
