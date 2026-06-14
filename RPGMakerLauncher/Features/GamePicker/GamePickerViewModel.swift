import Combine
import Foundation

@MainActor
final class GamePickerViewModel: ObservableObject {
    @Published private(set) var state: GamePickerState

    private let folderPicker: FolderPicking
    private let detectGameUseCase: DetectGameUseCaseProtocol
    private let onGameDetected: (GameInfo) -> Void

    init(
        initialState: GamePickerState = GamePickerState(),
        folderPicker: FolderPicking,
        detectGameUseCase: DetectGameUseCaseProtocol,
        onGameDetected: @escaping (GameInfo) -> Void
    ) {
        state = initialState
        self.folderPicker = folderPicker
        self.detectGameUseCase = detectGameUseCase
        self.onGameDetected = onGameDetected
    }

    func send(_ action: GamePickerAction) {
        switch action {
        case .pickFolderButtonTapped:
            state.isPicking = true
            let url = folderPicker.pickFolder()
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                if let url {
                    send(.folderPicked(url))
                } else {
                    state.isPicking = false
                }
            }
        case .folderPicked(let url):
            detectGame(at: url)
        case .clearSelection:
            state.pickedGame = nil
        case .clearError:
            state.errorMessage = nil
        }
    }

    private func detectGame(at url: URL) {
        defer { state.isPicking = false }
        do {
            let game = try detectGameUseCase.execute(folderURL: url)
            state.pickedGame = game
            onGameDetected(game)
        } catch {
            state.errorMessage = error.localizedDescription
        }
    }
}
