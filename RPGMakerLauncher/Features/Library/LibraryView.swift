import SwiftUI

struct LibraryView: View {
    @ObservedObject var viewModel: LibraryViewModel
    @ObservedObject var gamePickerViewModel: GamePickerViewModel

    private let makeGameDetailViewModel: (LibraryGame, @escaping () -> Void) -> GameDetailViewModel
    private let makeLaunchSettingsViewModel: () -> LaunchSettingsViewModel

    init(
        viewModel: LibraryViewModel,
        gamePickerViewModel: GamePickerViewModel,
        makeGameDetailViewModel: @escaping (LibraryGame, @escaping () -> Void) -> GameDetailViewModel,
        makeLaunchSettingsViewModel: @escaping () -> LaunchSettingsViewModel
    ) {
        self.viewModel = viewModel
        self.gamePickerViewModel = gamePickerViewModel
        self.makeGameDetailViewModel = makeGameDetailViewModel
        self.makeLaunchSettingsViewModel = makeLaunchSettingsViewModel
    }

    var body: some View {
        NavigationSplitView {
            LibrarySidebarView(
                games: viewModel.state.games,
                tags: viewModel.state.allTags,
                selection: Binding(
                    get: { viewModel.state.filter },
                    set: { viewModel.send(.filterChanged($0 ?? .all)) }
                ),
                onAddGame: { gamePickerViewModel.send(.pickFolderButtonTapped) }
            )
        } content: {
            LibraryGridView(
                games: viewModel.state.displayedGames,
                selectedGameID: viewModel.state.selectedGameID,
                searchText: Binding(
                    get: { viewModel.state.searchText },
                    set: { viewModel.send(.searchTextChanged($0)) }
                ),
                sortOption: Binding(
                    get: { viewModel.state.sortOption },
                    set: { viewModel.send(.sortOptionChanged($0)) }
                ),
                onAddGame: { gamePickerViewModel.send(.pickFolderButtonTapped) },
                onSelect: { viewModel.send(.selectGame($0)) },
                onLaunch: { viewModel.send(.launchGame($0)) },
                onRemove: { viewModel.send(.removeGame($0)) }
            )
        } detail: {
            if let game = viewModel.state.selectedGame {
                GameDetailView(
                    viewModel: makeGameDetailViewModel(game) {
                        viewModel.send(.reload)
                    },
                    launchSettingsViewModel: makeLaunchSettingsViewModel()
                )
                .id(game.id)
            } else {
                EmptyStateView(
                    systemImage: "gamecontroller",
                    title: "ゲームを選択してください",
                    message: "ライブラリのカードを選ぶと詳細を編集できます。"
                )
            }
        }
        .navigationSplitViewStyle(.balanced)
        .frame(minWidth: 1060, minHeight: 650)
        .onAppear { viewModel.send(.onAppear) }
        .alert("エラー", isPresented: errorBinding) {
            Button("OK", role: .cancel) { viewModel.send(.clearError) }
        } message: {
            Text(activeErrorMessage ?? "不明なエラーです。")
        }
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { activeErrorMessage != nil },
            set: {
                if !$0 {
                    viewModel.send(.clearError)
                    gamePickerViewModel.send(.clearError)
                }
            }
        )
    }

    private var activeErrorMessage: String? {
        viewModel.state.errorMessage ?? gamePickerViewModel.state.errorMessage
    }
}
