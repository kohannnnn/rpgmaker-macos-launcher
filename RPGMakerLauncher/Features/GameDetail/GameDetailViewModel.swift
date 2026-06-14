import Combine
import Foundation

@MainActor
final class GameDetailViewModel: ObservableObject {
    @Published private(set) var state: GameDetailState

    private let loadLibraryGamesUseCase: LoadLibraryGamesUseCaseProtocol
    private let updateGameMetadataUseCase: UpdateGameMetadataUseCase
    private let importThumbnailUseCase: ImportThumbnailUseCase
    private let launchGameUseCase: LaunchGameUseCaseProtocol
    private let removeGameFromLibraryUseCase: RemoveGameFromLibraryUseCaseProtocol
    private let thumbnailPicker: ThumbnailPicking
    private let fileRevealer: FileRevealing
    private let onLibraryChanged: () -> Void

    init(
        initialState: GameDetailState,
        loadLibraryGamesUseCase: LoadLibraryGamesUseCaseProtocol,
        updateGameMetadataUseCase: UpdateGameMetadataUseCase,
        importThumbnailUseCase: ImportThumbnailUseCase,
        launchGameUseCase: LaunchGameUseCaseProtocol,
        removeGameFromLibraryUseCase: RemoveGameFromLibraryUseCaseProtocol,
        thumbnailPicker: ThumbnailPicking,
        fileRevealer: FileRevealing,
        onLibraryChanged: @escaping () -> Void
    ) {
        state = initialState
        self.loadLibraryGamesUseCase = loadLibraryGamesUseCase
        self.updateGameMetadataUseCase = updateGameMetadataUseCase
        self.importThumbnailUseCase = importThumbnailUseCase
        self.launchGameUseCase = launchGameUseCase
        self.removeGameFromLibraryUseCase = removeGameFromLibraryUseCase
        self.thumbnailPicker = thumbnailPicker
        self.fileRevealer = fileRevealer
        self.onLibraryChanged = onLibraryChanged
    }

    func send(_ action: GameDetailAction) {
        if reduceState(for: action) {
            return
        }

        switch action {
        case .saveMetadata:
            saveMetadata()
        case .pickThumbnail:
            pickThumbnail()
        case .thumbnailPicked(let url):
            importThumbnail(url)
        case .launch:
            launch()
        case .openFolder:
            if let url = state.game?.folderURL { fileRevealer.reveal(url) }
        case .deleteConfirmed:
            removeGame()
        default:
            break
        }
    }

    private func reduceState(for action: GameDetailAction) -> Bool {
        switch action {
        case .setGame(let game):
            state = GameDetailState(game: game)
        case .titleChanged(let title):
            state.title = title
        case .noteChanged(let note):
            state.note = note
        case .tagsChanged(let tags):
            state.tagsText = tags
        case .deleteRequested:
            state.showsDeleteConfirmation = true
        case .deleteCancelled:
            state.showsDeleteConfirmation = false
        case .clearError:
            state.errorMessage = nil
        default:
            return false
        }
        return true
    }

    private func saveMetadata() {
        guard let game = state.game else { return }
        do {
            let tags = state.tagsText.split(separator: ",").map(String.init)
            let updated = try updateGameMetadataUseCase.execute(
                game: game,
                title: state.title,
                note: state.note,
                tags: tags
            )
            state = GameDetailState(game: updated)
            onLibraryChanged()
        } catch {
            state.errorMessage = error.localizedDescription
        }
    }

    private func pickThumbnail() {
        guard let game = state.game else { return }
        state.isSelectingThumbnail = true
        let url = thumbnailPicker.pickThumbnail(
            for: game,
            encryptedExtensions: importThumbnailUseCase.encryptedImageExtensions
        )
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            state.isSelectingThumbnail = false
            if let url {
                send(.thumbnailPicked(url))
            }
        }
    }

    private func importThumbnail(_ url: URL) {
        guard let game = state.game else { return }
        do {
            let updated = try importThumbnailUseCase.execute(sourceURL: url, game: game)
            state.game = updated
            onLibraryChanged()
        } catch {
            state.errorMessage = LauncherError.thumbnailImportFailed(error).localizedDescription
        }
    }

    private func launch() {
        guard let game = state.game else { return }
        state.isLaunching = true
        do {
            try launchGameUseCase.execute(game) { [weak self] _ in
                Task { @MainActor [weak self] in
                    self?.reloadGame()
                }
            }
            state.isLaunching = false
            reloadGame()
        } catch {
            state.isLaunching = false
            state.errorMessage = error.localizedDescription
        }
    }

    private func reloadGame() {
        guard let id = state.game?.id else { return }
        do {
            if let updated = try loadLibraryGamesUseCase.execute().first(where: { $0.id == id }) {
                state.game = updated
            }
            onLibraryChanged()
        } catch {
            state.errorMessage = error.localizedDescription
        }
    }

    private func removeGame() {
        guard let id = state.game?.id else { return }
        do {
            try removeGameFromLibraryUseCase.execute(id: id)
            state = GameDetailState()
            onLibraryChanged()
        } catch {
            state.showsDeleteConfirmation = false
            state.errorMessage = error.localizedDescription
        }
    }
}
