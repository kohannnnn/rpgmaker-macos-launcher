import Foundation

protocol LaunchGameUseCaseProtocol {
    func execute(
        _ game: LibraryGame,
        onTermination: (@Sendable (TimeInterval) -> Void)?
    ) throws
}

final class LaunchGameUseCase: LaunchGameUseCaseProtocol {
    private let launcher: GameLaunching
    private let launchSettingsRepository: LaunchSettingsRepository
    private let gameLibraryRepository: GameLibraryRepository
    private let recentGameRepository: RecentGameRepository
    private let updatePlayTimeUseCase: UpdatePlayTimeUseCaseProtocol

    init(
        launcher: GameLaunching,
        launchSettingsRepository: LaunchSettingsRepository,
        gameLibraryRepository: GameLibraryRepository,
        recentGameRepository: RecentGameRepository,
        updatePlayTimeUseCase: UpdatePlayTimeUseCaseProtocol
    ) {
        self.launcher = launcher
        self.launchSettingsRepository = launchSettingsRepository
        self.gameLibraryRepository = gameLibraryRepository
        self.recentGameRepository = recentGameRepository
        self.updatePlayTimeUseCase = updatePlayTimeUseCase
    }

    func execute(
        _ game: LibraryGame,
        onTermination: (@Sendable (TimeInterval) -> Void)? = nil
    ) throws {
        let settings = try launchSettingsRepository.loadSettings()
        let gameID = game.id
        try launcher.launch(game: game.gameInfo, settings: settings) { [updatePlayTimeUseCase] duration in
            try? updatePlayTimeUseCase.execute(gameID: gameID, duration: duration)
            onTermination?(duration)
        }

        var updated = game
        updated.lastPlayedAt = Date()
        updated.launchCount += 1
        try gameLibraryRepository.updateGame(updated)
        try recentGameRepository.record(updated.gameInfo, openedAt: updated.lastPlayedAt ?? Date())
    }
}
