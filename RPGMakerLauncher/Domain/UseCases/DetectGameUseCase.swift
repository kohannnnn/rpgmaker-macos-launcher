import Foundation

protocol DetectGameUseCaseProtocol {
    func execute(folderURL: URL) throws -> GameInfo
}

final class DetectGameUseCase: DetectGameUseCaseProtocol {
    private let gameDetector: GameDetector

    init(gameDetector: GameDetector) {
        self.gameDetector = gameDetector
    }

    func execute(folderURL: URL) throws -> GameInfo {
        try gameDetector.detectGame(in: folderURL)
    }
}
