import AppKit
import Foundation

@MainActor
protocol FolderPicking {
    func pickFolder() -> URL?
}

@MainActor
final class FolderPicker: FolderPicking {
    func pickFolder() -> URL? {
        let panel = NSOpenPanel()
        panel.title = "RPG Makerゲームフォルダを選択"
        panel.prompt = "選択"
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = false
        return panel.runModal() == .OK ? panel.url : nil
    }
}
