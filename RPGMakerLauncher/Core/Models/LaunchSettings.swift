import Foundation

struct LaunchSettings: Codable, Equatable {
    var windowWidth: Int
    var windowHeight: Int
    var fullscreen: Bool
    var customNWJSPath: URL?

    static let defaults = LaunchSettings(
        windowWidth: 1280,
        windowHeight: 720,
        fullscreen: false,
        customNWJSPath: nil
    )

    static let `default` = defaults
}
