struct RecentGamesState {
    var games: [RecentGame] = []
    var selectedGame: RecentGame?
    var isLoading = false
    var errorMessage: String?
}
