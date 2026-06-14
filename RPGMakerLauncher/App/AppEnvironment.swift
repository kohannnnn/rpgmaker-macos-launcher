import Combine

@MainActor
final class AppEnvironment: ObservableObject {
    let gameLibraryRepository: GameLibraryRepository
    let recentGameRepository: RecentGameRepository
    let launchSettingsRepository: LaunchSettingsRepository
    let thumbnailRepository: ThumbnailRepository

    let detectGameUseCase: DetectGameUseCase
    let launchGameUseCase: LaunchGameUseCase
    let addGameToLibraryUseCase: AddGameToLibraryUseCase
    let loadLibraryGamesUseCase: LoadLibraryGamesUseCase
    let removeGameFromLibraryUseCase: RemoveGameFromLibraryUseCase
    let updatePlayTimeUseCase: UpdatePlayTimeUseCase
    let updateGameMetadataUseCase: UpdateGameMetadataUseCase
    let importThumbnailUseCase: ImportThumbnailUseCase
    let loadLaunchSettingsUseCase: LoadLaunchSettingsUseCase
    let saveLaunchSettingsUseCase: SaveLaunchSettingsUseCase
    let loadRecentGamesUseCase: LoadRecentGamesUseCase
    let clearRecentGamesUseCase: ClearRecentGamesUseCase

    private let folderPicker: FolderPicking
    private let thumbnailPicker: ThumbnailPicking
    private let applicationPicker: ApplicationPicking
    private let fileRevealer: FileRevealing

    init() {
        let recentGameStore = RecentGameStore()
        let gameLibraryStore = GameLibraryStore(legacyStore: recentGameStore)
        let launchSettingsStore = LaunchSettingsStore()
        let thumbnailStore = ThumbnailStore()

        let gameLibraryRepository = FileGameLibraryRepository(store: gameLibraryStore)
        let recentGameRepository = FileRecentGameRepository(store: recentGameStore)
        let launchSettingsRepository = FileLaunchSettingsRepository(store: launchSettingsStore)
        let thumbnailRepository = FileThumbnailRepository(store: thumbnailStore)

        self.gameLibraryRepository = gameLibraryRepository
        self.recentGameRepository = recentGameRepository
        self.launchSettingsRepository = launchSettingsRepository
        self.thumbnailRepository = thumbnailRepository

        let runtimeLocator = NWJSRuntimeLocator()
        let packageBuilder = NWJSPackageBuilder()
        let nwjsLauncher = NWJSLauncher(
            runtimeLocator: runtimeLocator,
            packageBuilder: packageBuilder
        )
        let gameDetector = GameDetector()
        let updatePlayTimeUseCase = UpdatePlayTimeUseCase(repository: gameLibraryRepository)

        detectGameUseCase = DetectGameUseCase(gameDetector: gameDetector)
        loadLibraryGamesUseCase = LoadLibraryGamesUseCase(repository: gameLibraryRepository)
        addGameToLibraryUseCase = AddGameToLibraryUseCase(
            repository: gameLibraryRepository,
            thumbnailRepository: thumbnailRepository
        )
        removeGameFromLibraryUseCase = RemoveGameFromLibraryUseCase(
            repository: gameLibraryRepository,
            thumbnailRepository: thumbnailRepository
        )
        self.updatePlayTimeUseCase = updatePlayTimeUseCase
        launchGameUseCase = LaunchGameUseCase(
            launcher: nwjsLauncher,
            launchSettingsRepository: launchSettingsRepository,
            gameLibraryRepository: gameLibraryRepository,
            recentGameRepository: recentGameRepository,
            updatePlayTimeUseCase: updatePlayTimeUseCase
        )
        updateGameMetadataUseCase = UpdateGameMetadataUseCase(repository: gameLibraryRepository)
        importThumbnailUseCase = ImportThumbnailUseCase(
            thumbnailRepository: thumbnailRepository,
            gameLibraryRepository: gameLibraryRepository
        )
        loadLaunchSettingsUseCase = LoadLaunchSettingsUseCase(repository: launchSettingsRepository)
        saveLaunchSettingsUseCase = SaveLaunchSettingsUseCase(repository: launchSettingsRepository)
        loadRecentGamesUseCase = LoadRecentGamesUseCase(repository: recentGameRepository)
        clearRecentGamesUseCase = ClearRecentGamesUseCase(repository: recentGameRepository)

        folderPicker = FolderPicker()
        thumbnailPicker = ThumbnailPicker()
        applicationPicker = ApplicationPicker()
        fileRevealer = FileRevealer()
    }

    func makeLauncherViewModel() -> LauncherViewModel {
        LauncherViewModel()
    }

    func makeLibraryViewModel() -> LibraryViewModel {
        LibraryViewModel(
            loadLibraryGamesUseCase: loadLibraryGamesUseCase,
            addGameToLibraryUseCase: addGameToLibraryUseCase,
            launchGameUseCase: launchGameUseCase,
            removeGameFromLibraryUseCase: removeGameFromLibraryUseCase
        )
    }

    func makeGamePickerViewModel(onGameDetected: @escaping (GameInfo) -> Void) -> GamePickerViewModel {
        GamePickerViewModel(
            folderPicker: folderPicker,
            detectGameUseCase: detectGameUseCase,
            onGameDetected: onGameDetected
        )
    }

    func makeGameDetailViewModel(
        game: LibraryGame,
        onLibraryChanged: @escaping () -> Void
    ) -> GameDetailViewModel {
        GameDetailViewModel(
            initialState: GameDetailState(game: game),
            loadLibraryGamesUseCase: loadLibraryGamesUseCase,
            updateGameMetadataUseCase: updateGameMetadataUseCase,
            importThumbnailUseCase: importThumbnailUseCase,
            launchGameUseCase: launchGameUseCase,
            removeGameFromLibraryUseCase: removeGameFromLibraryUseCase,
            thumbnailPicker: thumbnailPicker,
            fileRevealer: fileRevealer,
            onLibraryChanged: onLibraryChanged
        )
    }

    func makeLaunchSettingsViewModel() -> LaunchSettingsViewModel {
        LaunchSettingsViewModel(
            loadSettingsUseCase: loadLaunchSettingsUseCase,
            saveSettingsUseCase: saveLaunchSettingsUseCase,
            applicationPicker: applicationPicker
        )
    }

    func makeRecentGamesViewModel(onSelect: @escaping (RecentGame) -> Void = { _ in }) -> RecentGamesViewModel {
        RecentGamesViewModel(
            loadRecentGamesUseCase: loadRecentGamesUseCase,
            clearRecentGamesUseCase: clearRecentGamesUseCase,
            onSelect: onSelect
        )
    }
}
