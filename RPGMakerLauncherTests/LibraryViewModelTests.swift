import XCTest

#if canImport(RPGMakerLauncher)
@testable import RPGMakerLauncher
#else
@testable import RPGMakerLauncherCore
#endif

@MainActor
final class LibraryViewModelTests: XCTestCase {
    func testOnAppearLoadsLibraryGames() {
        let game = makeGame(title: "Loaded Game")
        let load = LoadLibraryGamesMock(result: .success([game]))
        let viewModel = makeViewModel(load: load)

        viewModel.send(.onAppear)

        XCTAssertEqual(viewModel.state.games, [game])
        XCTAssertEqual(viewModel.state.selectedGameID, game.id)
        XCTAssertEqual(load.callCount, 1)
    }

    func testSelectGameUpdatesSelectedGame() {
        let first = makeGame(title: "First")
        let second = makeGame(title: "Second")
        let viewModel = makeViewModel(load: LoadLibraryGamesMock(result: .success([first, second])))
        viewModel.send(.onAppear)

        viewModel.send(.selectGame(second.id))

        XCTAssertEqual(viewModel.state.selectedGame, second)
    }

    func testSearchTextChangedUpdatesSearchText() {
        let viewModel = makeViewModel()

        viewModel.send(.searchTextChanged("MV game"))

        XCTAssertEqual(viewModel.state.searchText, "MV game")
    }

    func testLaunchGameCallsUseCase() {
        let game = makeGame(title: "Launch Game")
        let launch = LaunchGameMock()
        let viewModel = makeViewModel(
            initialState: LibraryState(games: [game], selectedGameID: game.id),
            load: LoadLibraryGamesMock(result: .success([game])),
            launch: launch
        )

        viewModel.send(.launchGame(game.id))

        XCTAssertEqual(launch.launchedGame, game)
    }

    func testLoadErrorUpdatesErrorMessage() {
        let load = LoadLibraryGamesMock(result: .failure(TestError.failed))
        let viewModel = makeViewModel(load: load)

        viewModel.send(.onAppear)

        XCTAssertEqual(viewModel.state.errorMessage, TestError.failed.localizedDescription)
        XCTAssertFalse(viewModel.state.isLoading)
    }

    private func makeViewModel(
        initialState: LibraryState = LibraryState(),
        load: LoadLibraryGamesMock = LoadLibraryGamesMock(result: .success([])),
        launch: LaunchGameMock = LaunchGameMock()
    ) -> LibraryViewModel {
        LibraryViewModel(
            initialState: initialState,
            loadLibraryGamesUseCase: load,
            addGameToLibraryUseCase: AddGameMock(),
            launchGameUseCase: launch,
            removeGameFromLibraryUseCase: RemoveGameMock()
        )
    }

    private func makeGame(title: String) -> LibraryGame {
        let root = URL(fileURLWithPath: "/tmp/\(title)", isDirectory: true)
        return LibraryGame(
            title: title,
            folderURL: root,
            launchIndexURL: root.appendingPathComponent("index.html"),
            engine: .mv
        )
    }
}

private final class LoadLibraryGamesMock: LoadLibraryGamesUseCaseProtocol {
    let result: Result<[LibraryGame], Error>
    private(set) var callCount = 0

    init(result: Result<[LibraryGame], Error>) {
        self.result = result
    }

    func execute() throws -> [LibraryGame] {
        callCount += 1
        return try result.get()
    }
}

private final class AddGameMock: AddGameToLibraryUseCaseProtocol {
    func execute(_ info: GameInfo) throws -> LibraryGame {
        LibraryGame(gameInfo: info)
    }
}

private final class LaunchGameMock: LaunchGameUseCaseProtocol {
    private(set) var launchedGame: LibraryGame?

    func execute(
        _ game: LibraryGame,
        onTermination: (@Sendable (TimeInterval) -> Void)?
    ) throws {
        launchedGame = game
    }
}

private final class RemoveGameMock: RemoveGameFromLibraryUseCaseProtocol {
    func execute(id: UUID) throws {}
}

private enum TestError: LocalizedError {
    case failed

    var errorDescription: String? {
        "test failure"
    }
}
