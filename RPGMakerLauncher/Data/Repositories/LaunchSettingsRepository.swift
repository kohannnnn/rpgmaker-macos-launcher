import Foundation

protocol LaunchSettingsRepository {
    func loadSettings() throws -> LaunchSettings
    func saveSettings(_ settings: LaunchSettings) throws
}

final class FileLaunchSettingsRepository: LaunchSettingsRepository {
    private let store: LaunchSettingsStore

    init(store: LaunchSettingsStore) {
        self.store = store
    }

    func loadSettings() throws -> LaunchSettings {
        store.load()
    }

    func saveSettings(_ settings: LaunchSettings) throws {
        store.save(settings)
    }
}
