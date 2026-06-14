import Foundation

enum LibraryAction {
    case onAppear
    case reload
    case gameDetected(GameInfo)
    case selectGame(UUID)
    case searchTextChanged(String)
    case filterChanged(LibraryFilter)
    case sortOptionChanged(LibrarySortOption)
    case launchGame(UUID)
    case removeGame(UUID)
    case clearError
}
