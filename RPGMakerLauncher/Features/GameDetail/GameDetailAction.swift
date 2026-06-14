import Foundation

enum GameDetailAction {
    case setGame(LibraryGame?)
    case titleChanged(String)
    case noteChanged(String)
    case tagsChanged(String)
    case saveMetadata
    case pickThumbnail
    case thumbnailPicked(URL)
    case launch
    case openFolder
    case deleteRequested
    case deleteConfirmed
    case deleteCancelled
    case clearError
}
