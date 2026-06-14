import Foundation

enum LibraryFilter: Hashable {
    case all
    case recent
    case engine(RPGMakerEngine)
    case tag(String)
}

enum LibrarySortOption: String, CaseIterable, Identifiable {
    case title = "タイトル"
    case recentlyPlayed = "最近プレイ"
    case playTime = "プレイ時間"
    case launchCount = "起動回数"
    case dateAdded = "登録日"

    var id: String {
        rawValue
    }
}
