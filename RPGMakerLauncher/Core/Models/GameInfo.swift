import Foundation

struct GameInfo: Codable, Identifiable, Equatable {
    let id: UUID
    var title: String
    var folderURL: URL
    var launchIndexURL: URL
    var engine: RPGMakerEngine
    var warnings: [String]

    init(
        id: UUID = UUID(),
        title: String,
        folderURL: URL,
        launchIndexURL: URL,
        engine: RPGMakerEngine,
        warnings: [String] = []
    ) {
        self.id = id
        self.title = title
        self.folderURL = folderURL
        self.launchIndexURL = launchIndexURL
        self.engine = engine
        self.warnings = warnings
    }
}
