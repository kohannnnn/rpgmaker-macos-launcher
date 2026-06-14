import Foundation

enum AppPaths {
    static var applicationSupportDirectory: URL {
        let baseDirectory = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first ?? FileManager.default.homeDirectoryForCurrentUser

        return baseDirectory.appendingPathComponent("RPGMakerLauncher", isDirectory: true)
    }

    static var launchPackagesDirectory: URL {
        applicationSupportDirectory
            .appendingPathComponent("LaunchPackages", isDirectory: true)
    }

    static var gameLibraryURL: URL {
        applicationSupportDirectory.appendingPathComponent("GameLibrary.json", isDirectory: false)
    }

    static var thumbnailsDirectory: URL {
        applicationSupportDirectory.appendingPathComponent("Thumbnails", isDirectory: true)
    }
}
