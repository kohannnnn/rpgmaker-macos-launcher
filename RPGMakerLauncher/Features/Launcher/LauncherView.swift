import SwiftUI

struct LauncherView: View {
    @StateObject private var viewModel: LauncherViewModel
    @StateObject private var libraryViewModel: LibraryViewModel
    @StateObject private var gamePickerViewModel: GamePickerViewModel
    private let environment: AppEnvironment

    init(viewModel: LauncherViewModel, environment: AppEnvironment) {
        let libraryViewModel = environment.makeLibraryViewModel()
        _viewModel = StateObject(wrappedValue: viewModel)
        _libraryViewModel = StateObject(wrappedValue: libraryViewModel)
        _gamePickerViewModel = StateObject(wrappedValue: environment.makeGamePickerViewModel {
            libraryViewModel.send(.gameDetected($0))
        })
        self.environment = environment
    }

    var body: some View {
        LibraryView(
            viewModel: libraryViewModel,
            gamePickerViewModel: gamePickerViewModel,
            makeGameDetailViewModel: { game, onChanged in
                environment.makeGameDetailViewModel(game: game, onLibraryChanged: onChanged)
            },
            makeLaunchSettingsViewModel: environment.makeLaunchSettingsViewModel
        )
        .onAppear { viewModel.send(.onAppear) }
    }
}
