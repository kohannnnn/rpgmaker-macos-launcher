import AppKit
import Foundation

enum ThumbnailStoreError: LocalizedError {
    case encryptionInfoNotFound(URL)
    case invalidEncryptionKey(URL)
    case invalidEncryptedImage(URL)
    case unsupportedImage(URL)

    var errorDescription: String? {
        switch self {
        case .encryptionInfoNotFound(let url):
            "暗号鍵が見つかりません。ゲームの data/System.json を確認してください: \(url.path)"
        case .invalidEncryptionKey(let url):
            "ゲームの暗号鍵を読み取れませんでした: \(url.path)"
        case .invalidEncryptedImage(let url):
            "RPG Makerの暗号化画像として読み取れませんでした: \(url.path)"
        case .unsupportedImage(let url):
            "画像ファイルとして読み取れませんでした: \(url.path)"
        }
    }
}

final class ThumbnailStore {
    static let encryptedImageExtensions = ["rpgmvp", "png_"]

    private let fileManager: FileManager
    private let directoryURL: URL

    init(
        fileManager: FileManager = .default,
        directoryURL: URL = AppPaths.thumbnailsDirectory
    ) {
        self.fileManager = fileManager
        self.directoryURL = directoryURL
    }

    func importThumbnail(from sourceURL: URL, for game: LibraryGame) throws -> URL {
        let imageData = try preparedImageData(from: sourceURL, for: game)
        try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)

        let destinationURL = directoryURL
            .appendingPathComponent(
                "\(game.id.uuidString)-\(UUID().uuidString)",
                isDirectory: false
            )
            .appendingPathExtension("png")
        try imageData.write(to: destinationURL, options: .atomic)
        try removeThumbnail(for: game.id, excluding: destinationURL)
        return destinationURL
    }

    func suggestedThumbnail(for game: GameInfo) -> URL? {
        let webRoot = game.launchIndexURL.deletingLastPathComponent()
        let candidates = [
            webRoot.appendingPathComponent("icon/icon.png"),
            game.folderURL.appendingPathComponent("icon/icon.png"),
            webRoot.appendingPathComponent("icon.png"),
            game.folderURL.appendingPathComponent("icon.png")
        ]
        return candidates.first { fileManager.fileExists(atPath: $0.path) }
    }

    func removeThumbnail(for gameID: UUID) throws {
        try removeThumbnail(for: gameID, excluding: nil)
    }

    private func preparedImageData(from sourceURL: URL, for game: LibraryGame) throws -> Data {
        let sourceData = try Data(contentsOf: sourceURL)
        let fileExtension = sourceURL.pathExtension.lowercased()
        let imageData: Data = if Self.encryptedImageExtensions.contains(fileExtension) {
            try decryptImageData(
                sourceData,
                sourceURL: sourceURL,
                webRootURL: game.launchIndexURL.deletingLastPathComponent()
            )
        } else {
            sourceData
        }

        guard let image = NSImage(data: imageData),
              let tiffData = image.tiffRepresentation,
              let representation = NSBitmapImageRep(data: tiffData),
              let pngData = representation.representation(using: .png, properties: [:])
        else {
            throw ThumbnailStoreError.unsupportedImage(sourceURL)
        }
        return pngData
    }

    private func decryptImageData(
        _ encryptedData: Data,
        sourceURL: URL,
        webRootURL: URL
    ) throws -> Data {
        let expectedHeader: [UInt8] = [
            0x52, 0x50, 0x47, 0x4D, 0x56, 0x00, 0x00, 0x00,
            0x00, 0x03, 0x01, 0x00, 0x00, 0x00, 0x00, 0x00
        ]
        guard encryptedData.count > expectedHeader.count,
              Array(encryptedData.prefix(expectedHeader.count)) == expectedHeader
        else {
            throw ThumbnailStoreError.invalidEncryptedImage(sourceURL)
        }

        let systemURL = webRootURL.appendingPathComponent("data/System.json")
        guard let systemData = try? Data(contentsOf: systemURL) else {
            throw ThumbnailStoreError.encryptionInfoNotFound(systemURL)
        }
        guard let system = try? JSONDecoder().decode(SystemEncryptionInfo.self, from: systemData),
              let key = encryptionKeyBytes(from: system.encryptionKey)
        else {
            throw ThumbnailStoreError.invalidEncryptionKey(systemURL)
        }

        var decryptedData = Data(encryptedData.dropFirst(expectedHeader.count))
        guard decryptedData.count >= key.count else {
            throw ThumbnailStoreError.invalidEncryptedImage(sourceURL)
        }
        decryptedData.withUnsafeMutableBytes { (bytes: UnsafeMutableRawBufferPointer) in
            for index in key.indices {
                bytes[index] ^= key[index]
            }
        }
        return decryptedData
    }

    private func encryptionKeyBytes(from key: String) -> [UInt8]? {
        guard key.count == 32 else { return nil }
        var bytes: [UInt8] = []
        var index = key.startIndex
        while index < key.endIndex {
            let nextIndex = key.index(index, offsetBy: 2)
            guard let byte = UInt8(key[index ..< nextIndex], radix: 16) else { return nil }
            bytes.append(byte)
            index = nextIndex
        }
        return bytes.count == 16 ? bytes : nil
    }

    private func removeThumbnail(for gameID: UUID, excluding excludedURL: URL?) throws {
        guard fileManager.fileExists(atPath: directoryURL.path) else { return }
        let contents = try fileManager.contentsOfDirectory(
            at: directoryURL,
            includingPropertiesForKeys: nil
        )
        let filenamePrefix = "\(gameID.uuidString)-"
        for url in contents where isThumbnail(url, for: gameID, filenamePrefix: filenamePrefix)
            && url.standardizedFileURL != excludedURL?.standardizedFileURL
        {
            try fileManager.removeItem(at: url)
        }
    }

    private func isThumbnail(_ url: URL, for gameID: UUID, filenamePrefix: String) -> Bool {
        let filename = url.deletingPathExtension().lastPathComponent
        return filename == gameID.uuidString || filename.hasPrefix(filenamePrefix)
    }
}

private struct SystemEncryptionInfo: Decodable {
    let encryptionKey: String
}
