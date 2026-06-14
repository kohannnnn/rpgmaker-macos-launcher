import Foundation

final class NWJSPackageBuilder {
    private let fileManager: FileManager
    private let launchPackagesDirectory: URL

    init(
        fileManager: FileManager = .default,
        launchPackagesDirectory: URL = AppPaths.launchPackagesDirectory
    ) {
        self.fileManager = fileManager
        self.launchPackagesDirectory = launchPackagesDirectory
    }

    func buildLaunchPackage(game: GameInfo, settings: LaunchSettings) throws -> URL {
        let packageDirectory = launchPackagesDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)

        do {
            try fileManager.createDirectory(at: packageDirectory, withIntermediateDirectories: true)
            try linkGameContents(from: game.folderURL, to: packageDirectory)

            var manifest = try existingManifest(in: game.folderURL)
            var window = manifest["window"] as? [String: Any] ?? [:]
            window["title"] = game.title
            window["width"] = settings.windowWidth
            window["height"] = settings.windowHeight
            window["fullscreen"] = settings.fullscreen
            window["resizable"] = true

            manifest["name"] = validPackageName(from: manifest["name"])
            manifest["main"] = relativeIndexPath(for: game)
            manifest["window"] = window
            manifest["nodejs"] = true

            let data = try JSONSerialization.data(
                withJSONObject: manifest,
                options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
            )
            try data.write(
                to: packageDirectory.appendingPathComponent("package.json"),
                options: .atomic
            )
            return packageDirectory
        } catch {
            try? fileManager.removeItem(at: packageDirectory)
            throw LauncherError.packageCreationFailed(error)
        }
    }

    private func existingManifest(in gameFolderURL: URL) throws -> [String: Any] {
        let packageURL = gameFolderURL.appendingPathComponent("package.json", isDirectory: false)
        guard fileManager.fileExists(atPath: packageURL.path) else { return [:] }
        let data = try Data(contentsOf: packageURL)
        return try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
    }

    private func validPackageName(from value: Any?) -> String {
        guard let name = value as? String,
              !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        else {
            return "rpg-maker-game"
        }
        return name
    }

    private func linkGameContents(from gameFolderURL: URL, to packageDirectory: URL) throws {
        let contents = try fileManager.contentsOfDirectory(
            at: gameFolderURL,
            includingPropertiesForKeys: nil
        )
        for sourceURL in contents where sourceURL.lastPathComponent != "package.json" {
            let destinationURL = packageDirectory.appendingPathComponent(sourceURL.lastPathComponent)
            try fileManager.createSymbolicLink(at: destinationURL, withDestinationURL: sourceURL)
        }
    }

    private func relativeIndexPath(for game: GameInfo) -> String {
        let rootComponents = game.folderURL.standardizedFileURL.pathComponents
        let indexComponents = game.launchIndexURL.standardizedFileURL.pathComponents
        return indexComponents.dropFirst(rootComponents.count).joined(separator: "/")
    }
}
