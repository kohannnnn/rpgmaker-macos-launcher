import Foundation

struct RecentGame: Codable, Identifiable, Equatable {
    let id: UUID
    var title: String
    var folderURL: URL
    var launchIndexURL: URL
    var engine: RPGMakerEngine
    var lastOpenedAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        folderURL: URL,
        launchIndexURL: URL,
        engine: RPGMakerEngine,
        lastOpenedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.folderURL = folderURL
        self.launchIndexURL = launchIndexURL
        self.engine = engine
        self.lastOpenedAt = lastOpenedAt
    }
}
