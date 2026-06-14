struct GameDetailState {
    var game: LibraryGame?
    var title = ""
    var note = ""
    var tagsText = ""
    var isLaunching = false
    var isSelectingThumbnail = false
    var showsDeleteConfirmation = false
    var errorMessage: String?

    init(game: LibraryGame? = nil) {
        self.game = game
        title = game?.title ?? ""
        note = game?.note ?? ""
        tagsText = game?.tags.joined(separator: ", ") ?? ""
    }
}
