import Combine

@MainActor
final class RecentGamesViewModel: ObservableObject {
    @Published private(set) var state: RecentGamesState

    private let loadRecentGamesUseCase: LoadRecentGamesUseCaseProtocol
    private let clearRecentGamesUseCase: ClearRecentGamesUseCaseProtocol
    private let onSelect: (RecentGame) -> Void

    init(
        initialState: RecentGamesState = RecentGamesState(),
        loadRecentGamesUseCase: LoadRecentGamesUseCaseProtocol,
        clearRecentGamesUseCase: ClearRecentGamesUseCaseProtocol,
        onSelect: @escaping (RecentGame) -> Void = { _ in }
    ) {
        state = initialState
        self.loadRecentGamesUseCase = loadRecentGamesUseCase
        self.clearRecentGamesUseCase = clearRecentGamesUseCase
        self.onSelect = onSelect
    }

    func send(_ action: RecentGamesAction) {
        switch action {
        case .onAppear, .reload:
            loadGames()
        case .selectGame(let game):
            state.selectedGame = game
            onSelect(game)
        case .clear:
            do {
                try clearRecentGamesUseCase.execute()
                state.games = []
                state.selectedGame = nil
            } catch {
                state.errorMessage = error.localizedDescription
            }
        case .clearError:
            state.errorMessage = nil
        }
    }

    private func loadGames() {
        state.isLoading = true
        defer { state.isLoading = false }
        do {
            state.games = try loadRecentGamesUseCase.execute()
        } catch {
            state.errorMessage = error.localizedDescription
        }
    }
}
