import Foundation

final class NWJSRuntimeLocator {
    private let fileManager: FileManager
    private let bundle: Bundle
    private let currentDirectoryURL: URL
    private let developmentRootURL: URL?

    init(
        fileManager: FileManager = .default,
        bundle: Bundle = .main,
        currentDirectoryURL: URL = URL(fileURLWithPath: FileManager.default.currentDirectoryPath),
        developmentRootURL: URL? = NWJSRuntimeLocator.compiledSourceRoot
    ) {
        self.fileManager = fileManager
        self.bundle = bundle
        self.currentDirectoryURL = currentDirectoryURL
        self.developmentRootURL = developmentRootURL
    }

    func locateRuntime(customPath: URL?) -> URL? {
        if let resourceURL = bundle.resourceURL {
            let bundledRuntime = resourceURL.appendingPathComponent("nwjs/nwjs.app", isDirectory: true)
            if isRuntime(at: bundledRuntime) {
                return bundledRuntime
            }
        }

        for repositoryURL in repositoryCandidates() {
            let developmentRuntime = repositoryURL.appendingPathComponent("Runtime/nwjs/nwjs.app", isDirectory: true)
            if isRuntime(at: developmentRuntime) {
                return developmentRuntime
            }
        }

        if let customPath, isRuntime(at: customPath) {
            return customPath.standardizedFileURL
        }

        return nil
    }

    private func repositoryCandidates() -> [URL] {
        var candidates = developmentRootURL.map { [$0.standardizedFileURL] } ?? []
        var candidate = currentDirectoryURL.standardizedFileURL
        for _ in 0 ..< 8 {
            if !candidates.contains(candidate) {
                candidates.append(candidate)
            }
            let parent = candidate.deletingLastPathComponent()
            if parent == candidate { break }
            candidate = parent
        }
        return candidates
    }

    private static var compiledSourceRoot: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
    }

    private func isRuntime(at url: URL) -> Bool {
        var isDirectory: ObjCBool = false
        return fileManager.fileExists(atPath: url.path, isDirectory: &isDirectory) && isDirectory.boolValue
    }
}
