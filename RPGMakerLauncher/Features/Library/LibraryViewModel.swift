import Combine
import Foundation

@MainActor
final class LibraryViewModel: ObservableObject {
    @Published private(set) var state: LibraryState

    private let loadLibraryGamesUseCase: LoadLibraryGamesUseCaseProtocol
    private let addGameToLibraryUseCase: AddGameToLibraryUseCaseProtocol
    private let launchGameUseCase: LaunchGameUseCaseProtocol
    private let removeGameFromLibraryUseCase: RemoveGameFromLibraryUseCaseProtocol

    init(
        initialState: LibraryState = LibraryState(),
        loadLibraryGamesUseCase: LoadLibraryGamesUseCaseProtocol,
        addGameToLibraryUseCase: AddGameToLibraryUseCaseProtocol,
        launchGameUseCase: LaunchGameUseCaseProtocol,
        removeGameFromLibraryUseCase: RemoveGameFromLibraryUseCaseProtocol
    ) {
        state = initialState
        self.loadLibraryGamesUseCase = loadLibraryGamesUseCase
        self.addGameToLibraryUseCase = addGameToLibraryUseCase
        self.launchGameUseCase = launchGameUseCase
        self.removeGameFromLibraryUseCase = removeGameFromLibraryUseCase
    }

    func send(_ action: LibraryAction) {
        switch action {
        case .onAppear, .reload:
            loadGames()
        case .gameDetected(let info):
            addGame(info)
        case .selectGame(let id):
            state.selectedGameID = id
        case .searchTextChanged(let text):
            state.searchText = text
        case .filterChanged(let filter):
            state.filter = filter
        case .sortOptionChanged(let option):
            state.sortOption = option
        case .launchGame(let id):
            launchGame(id: id)
        case .removeGame(let id):
            removeGame(id: id)
        case .clearError:
            state.errorMessage = nil
        }
    }

    private func loadGames(selecting preferredID: UUID? = nil) {
        state.isLoading = true
        defer { state.isLoading = false }
        do {
            state.games = try loadLibraryGamesUseCase.execute()
            let selectedID = preferredID ?? state.selectedGameID
            if let selectedID, state.games.contains(where: { $0.id == selectedID }) {
                state.selectedGameID = selectedID
            } else {
                state.selectedGameID = state.games.first?.id
            }
        } catch {
            state.errorMessage = error.localizedDescription
        }
    }

    private func addGame(_ info: GameInfo) {
        do {
            let game = try addGameToLibraryUseCase.execute(info)
            loadGames(selecting: game.id)
        } catch {
            state.errorMessage = error.localizedDescription
        }
    }

    private func launchGame(id: UUID) {
        guard let game = state.games.first(where: { $0.id == id }) else { return }
        state.isLaunching = true
        do {
            try launchGameUseCase.execute(game) { [weak self] _ in
                Task { @MainActor [weak self] in
                    self?.send(.reload)
                }
            }
            state.isLaunching = false
            loadGames(selecting: id)
        } catch {
            state.isLaunching = false
            state.errorMessage = error.localizedDescription
        }
    }

    private func removeGame(id: UUID) {
        do {
            try removeGameFromLibraryUseCase.execute(id: id)
            loadGames()
        } catch {
            state.errorMessage = error.localizedDescription
        }
    }
}
