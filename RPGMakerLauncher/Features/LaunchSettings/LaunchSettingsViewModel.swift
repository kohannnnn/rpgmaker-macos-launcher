import Combine
import Foundation

@MainActor
final class LaunchSettingsViewModel: ObservableObject {
    @Published private(set) var state: LaunchSettingsState

    private let loadSettingsUseCase: LoadLaunchSettingsUseCaseProtocol
    private let saveSettingsUseCase: SaveLaunchSettingsUseCaseProtocol
    private let applicationPicker: ApplicationPicking

    init(
        initialState: LaunchSettingsState = LaunchSettingsState(),
        loadSettingsUseCase: LoadLaunchSettingsUseCaseProtocol,
        saveSettingsUseCase: SaveLaunchSettingsUseCaseProtocol,
        applicationPicker: ApplicationPicking
    ) {
        state = initialState
        self.loadSettingsUseCase = loadSettingsUseCase
        self.saveSettingsUseCase = saveSettingsUseCase
        self.applicationPicker = applicationPicker
    }

    func send(_ action: LaunchSettingsAction) {
        switch action {
        case .onAppear:
            loadSettings()
        case .windowWidthChanged(let width):
            state.settings.windowWidth = width
            saveSettings()
        case .windowHeightChanged(let height):
            state.settings.windowHeight = height
            saveSettings()
        case .fullscreenChanged(let fullscreen):
            state.settings.fullscreen = fullscreen
            saveSettings()
        case .pickCustomNWJSPath:
            if let url = applicationPicker.pickApplication() {
                DispatchQueue.main.async { [weak self] in
                    self?.send(.customNWJSPathChanged(url))
                }
            }
        case .customNWJSPathChanged(let url):
            state.settings.customNWJSPath = url
            saveSettings()
        case .save:
            saveSettings()
        case .clearError:
            state.errorMessage = nil
        }
    }

    private func loadSettings() {
        do {
            state.settings = try loadSettingsUseCase.execute()
        } catch {
            state.errorMessage = error.localizedDescription
        }
    }

    private func saveSettings() {
        state.isSaving = true
        defer { state.isSaving = false }
        do {
            try saveSettingsUseCase.execute(state.settings)
        } catch {
            state.errorMessage = error.localizedDescription
        }
    }
}
