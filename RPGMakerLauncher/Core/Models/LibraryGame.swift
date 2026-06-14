import Foundation

struct LibraryGame: Codable, Identifiable, Equatable {
    let id: UUID
    var title: String
    var folderURL: URL
    var launchIndexURL: URL
    var engine: RPGMakerEngine
    var addedAt: Date
    var lastPlayedAt: Date?
    var totalPlayTime: TimeInterval
    var launchCount: Int
    var note: String
    var tags: [String]
    var thumbnailURL: URL?

    init(
        id: UUID = UUID(),
        title: String,
        folderURL: URL,
        launchIndexURL: URL,
        engine: RPGMakerEngine,
        addedAt: Date = Date(),
        lastPlayedAt: Date? = nil,
        totalPlayTime: TimeInterval = 0,
        launchCount: Int = 0,
        note: String = "",
        tags: [String] = [],
        thumbnailURL: URL? = nil
    ) {
        self.id = id
        self.title = title
        self.folderURL = folderURL
        self.launchIndexURL = launchIndexURL
        self.engine = engine
        self.addedAt = addedAt
        self.lastPlayedAt = lastPlayedAt
        self.totalPlayTime = totalPlayTime
        self.launchCount = launchCount
        self.note = note
        self.tags = tags
        self.thumbnailURL = thumbnailURL
    }

    init(gameInfo: GameInfo, addedAt: Date = Date()) {
        self.init(
            title: gameInfo.title,
            folderURL: gameInfo.folderURL,
            launchIndexURL: gameInfo.launchIndexURL,
            engine: gameInfo.engine,
            addedAt: addedAt
        )
    }

    var gameInfo: GameInfo {
        GameInfo(
            id: id,
            title: title,
            folderURL: folderURL,
            launchIndexURL: launchIndexURL,
            engine: engine,
            warnings: engine == .unknown
                ? ["MV/MZを判定できませんでした。HTMLゲームとして起動できます。"]
                : []
        )
    }
}
