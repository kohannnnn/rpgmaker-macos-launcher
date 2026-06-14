import Foundation

enum GamePickerAction {
    case pickFolderButtonTapped
    case folderPicked(URL)
    case clearSelection
    case clearError
}
