import Foundation

extension URL {
    var normalizedFilePath: String {
        resolvingSymlinksInPath().standardizedFileURL.path
    }
}
