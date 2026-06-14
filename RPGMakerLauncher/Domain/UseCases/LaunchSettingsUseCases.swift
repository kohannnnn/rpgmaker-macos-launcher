protocol LoadLaunchSettingsUseCaseProtocol {
    func execute() throws -> LaunchSettings
}

protocol SaveLaunchSettingsUseCaseProtocol {
    func execute(_ settings: LaunchSettings) throws
}

final class LoadLaunchSettingsUseCase: LoadLaunchSettingsUseCaseProtocol {
    private let repository: LaunchSettingsRepository

    init(repository: LaunchSettingsRepository) {
        self.repository = repository
    }

    func execute() throws -> LaunchSettings {
        try repository.loadSettings()
    }
}

final class SaveLaunchSettingsUseCase: SaveLaunchSettingsUseCaseProtocol {
    private let repository: LaunchSettingsRepository

    init(repository: LaunchSettingsRepository) {
        self.repository = repository
    }

    func execute(_ settings: LaunchSettings) throws {
        try repository.saveSettings(settings)
    }
}
