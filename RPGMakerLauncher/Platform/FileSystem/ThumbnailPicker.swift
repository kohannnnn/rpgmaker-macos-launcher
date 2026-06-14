import AppKit
import Foundation
import UniformTypeIdentifiers

@MainActor
protocol ThumbnailPicking {
    func pickThumbnail(for game: LibraryGame, encryptedExtensions: [String]) -> URL?
}

@MainActor
final class ThumbnailPicker: ThumbnailPicking {
    func pickThumbnail(for game: LibraryGame, encryptedExtensions: [String]) -> URL? {
        let panel = NSOpenPanel()
        panel.title = "サムネイル画像を選択"
        panel.message = "通常画像のほか、RPG Maker MV/MZの暗号化画像も選択できます。"
        panel.prompt = "選択"
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.allowedContentTypes = [.image] + encryptedExtensions.compactMap {
            UTType(filenameExtension: $0)
        }
        let imageDirectory = game.launchIndexURL
            .deletingLastPathComponent()
            .appendingPathComponent("img", isDirectory: true)
        if FileManager.default.fileExists(atPath: imageDirectory.path) {
            panel.directoryURL = imageDirectory
        }
        return panel.runModal() == .OK ? panel.url : nil
    }
}
