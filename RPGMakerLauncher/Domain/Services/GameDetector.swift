import Foundation

final class GameDetector {
    private let fileManager: FileManager

    init(fileManager: FileManager = .default) {
        self.fileManager = fileManager
    }

    func detectGame(in folderURL: URL) throws -> GameInfo {
        let folderURL = folderURL.standardizedFileURL
        let candidates = [
            folderURL.appendingPathComponent("www/index.html", isDirectory: false),
            folderURL.appendingPathComponent("index.html", isDirectory: false)
        ]

        guard let indexURL = candidates.first(where: { fileManager.fileExists(atPath: $0.path) }) else {
            throw LauncherError.indexNotFound(folderURL)
        }

        let webRoot = indexURL.deletingLastPathComponent()
        let engine = detectEngine(in: webRoot)
        let warnings = engine == .unknown
            ? ["MV/MZを判定できませんでした。HTMLゲームとして起動できます。"]
            : []

        return GameInfo(
            title: folderURL.lastPathComponent,
            folderURL: folderURL,
            launchIndexURL: indexURL,
            engine: engine,
            warnings: warnings
        )
    }

    private func detectEngine(in webRoot: URL) -> RPGMakerEngine {
        let jsDirectory = webRoot.appendingPathComponent("js", isDirectory: true)
        let mzFiles = ["rmmz_core.js", "rmmz_managers.js"]
        if mzFiles.allSatisfy({ fileManager.fileExists(atPath: jsDirectory.appendingPathComponent($0).path) }) {
            return .mz
        }

        let mvFiles = ["rpg_core.js", "rpg_managers.js"]
        if mvFiles.allSatisfy({ fileManager.fileExists(atPath: jsDirectory.appendingPathComponent($0).path) }) {
            return .mv
        }

        return .unknown
    }
}
