import AppKit
import Foundation

@MainActor
protocol FileRevealing {
    func reveal(_ url: URL)
}

@MainActor
final class FileRevealer: FileRevealing {
    func reveal(_ url: URL) {
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }
}
