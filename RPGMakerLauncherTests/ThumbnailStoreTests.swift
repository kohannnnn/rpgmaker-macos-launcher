import AppKit
import XCTest

#if canImport(RPGMakerLauncher)
@testable import RPGMakerLauncher
#else
@testable import RPGMakerLauncherCore
#endif

final class ThumbnailStoreTests: XCTestCase {
    func testImportsMVEncryptedImageAsPNG() throws {
        try assertEncryptedImageImport(fileExtension: "rpgmvp")
    }

    func testImportsMZEncryptedImageAsPNG() throws {
        try assertEncryptedImageImport(fileExtension: "png_")
    }

    private func assertEncryptedImageImport(fileExtension: String) throws {
        let fileManager = FileManager.default
        let root = fileManager.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        let webRoot = root.appendingPathComponent("Game", isDirectory: true)
        let dataDirectory = webRoot.appendingPathComponent("data", isDirectory: true)
        let thumbnailsDirectory = root.appendingPathComponent("Thumbnails", isDirectory: true)
        try fileManager.createDirectory(at: dataDirectory, withIntermediateDirectories: true)
        defer { try? fileManager.removeItem(at: root) }

        let fixtureEncryptionKey = String(repeating: "0123456789abcdef", count: 2)
        let systemData = try JSONSerialization.data(withJSONObject: ["encryptionKey": fixtureEncryptionKey])
        try systemData.write(to: dataDirectory.appendingPathComponent("System.json"))

        let pngData = try XCTUnwrap(Data(base64Encoded:
            "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII="))
        let encryptedURL = webRoot
            .appendingPathComponent("thumbnail")
            .appendingPathExtension(fileExtension)
        try encryptedImageData(from: pngData, key: fixtureEncryptionKey).write(to: encryptedURL)

        let game = LibraryGame(
            title: "Encrypted Game",
            folderURL: webRoot,
            launchIndexURL: webRoot.appendingPathComponent("index.html"),
            engine: fileExtension == "rpgmvp" ? .mv : .mz
        )
        let store = ThumbnailStore(directoryURL: thumbnailsDirectory)

        let importedURL = try store.importThumbnail(from: encryptedURL, for: game)

        XCTAssertEqual(importedURL.pathExtension, "png")
        XCTAssertTrue(fileManager.fileExists(atPath: importedURL.path))
        XCTAssertNotNil(NSImage(contentsOf: importedURL))
    }

    func testReplacingThumbnailUsesANewURLAndRemovesOldFile() throws {
        let fileManager = FileManager.default
        let root = fileManager.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        let webRoot = root.appendingPathComponent("Game", isDirectory: true)
        let thumbnailsDirectory = root.appendingPathComponent("Thumbnails", isDirectory: true)
        try fileManager.createDirectory(at: webRoot, withIntermediateDirectories: true)
        defer { try? fileManager.removeItem(at: root) }

        let imageURL = webRoot.appendingPathComponent("thumbnail.png")
        let pngData = try XCTUnwrap(Data(base64Encoded:
            "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII="))
        try pngData.write(to: imageURL)
        let game = LibraryGame(
            title: "Thumbnail Game",
            folderURL: webRoot,
            launchIndexURL: webRoot.appendingPathComponent("index.html"),
            engine: .mv
        )
        let store = ThumbnailStore(directoryURL: thumbnailsDirectory)

        let firstURL = try store.importThumbnail(from: imageURL, for: game)
        let secondURL = try store.importThumbnail(from: imageURL, for: game)

        XCTAssertNotEqual(firstURL, secondURL)
        XCTAssertFalse(fileManager.fileExists(atPath: firstURL.path))
        XCTAssertTrue(fileManager.fileExists(atPath: secondURL.path))
    }

    private func encryptedImageData(from pngData: Data, key: String) throws -> Data {
        let header: [UInt8] = [
            0x52, 0x50, 0x47, 0x4D, 0x56, 0x00, 0x00, 0x00,
            0x00, 0x03, 0x01, 0x00, 0x00, 0x00, 0x00, 0x00
        ]
        let keyBytes = try stride(from: 0, to: key.count, by: 2).map { offset in
            let start = key.index(key.startIndex, offsetBy: offset)
            let end = key.index(start, offsetBy: 2)
            return try XCTUnwrap(UInt8(key[start ..< end], radix: 16))
        }
        var body = pngData
        body.withUnsafeMutableBytes { (bytes: UnsafeMutableRawBufferPointer) in
            for index in keyBytes.indices {
                bytes[index] ^= keyBytes[index]
            }
        }
        return Data(header) + body
    }
}
