import AppKit
import Foundation
import UniformTypeIdentifiers

@MainActor
protocol ApplicationPicking {
    func pickApplication() -> URL?
}

@MainActor
final class ApplicationPicker: ApplicationPicking {
    func pickApplication() -> URL? {
        let panel = NSOpenPanel()
        panel.title = "nwjs.appを選択"
        panel.prompt = "選択"
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.treatsFilePackagesAsDirectories = false
        panel.allowedContentTypes = [.applicationBundle]
        return panel.runModal() == .OK ? panel.url : nil
    }
}
