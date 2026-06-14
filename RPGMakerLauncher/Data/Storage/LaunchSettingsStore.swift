import Foundation

final class LaunchSettingsStore {
    private let userDefaults: UserDefaults
    private let key: String

    init(userDefaults: UserDefaults = .standard, key: String = "launchSettings") {
        self.userDefaults = userDefaults
        self.key = key
    }

    func load() -> LaunchSettings {
        guard let data = userDefaults.data(forKey: key),
              let settings = try? JSONDecoder().decode(LaunchSettings.self, from: data)
        else {
            return .defaults
        }
        return settings
    }

    func save(_ settings: LaunchSettings) {
        guard let data = try? JSONEncoder().encode(settings) else { return }
        userDefaults.set(data, forKey: key)
    }
}
