import SwiftUI

struct RecentGamesView: View {
    @StateObject private var viewModel: RecentGamesViewModel

    init(viewModel: RecentGamesViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        Group {
            if viewModel.state.games.isEmpty {
                EmptyStateView(
                    systemImage: "clock",
                    title: "最近開いたゲームはありません",
                    message: "ゲームを起動すると、ここに表示されます。"
                )
            } else {
                List(viewModel.state.games) { game in
                    Button {
                        viewModel.send(.selectGame(game))
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(game.title).font(.headline).lineLimit(1)
                                Spacer()
                                Text(game.engine.rawValue).font(.caption).foregroundStyle(.secondary)
                            }
                            Text(game.folderURL.path).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                            Text(game.lastOpenedAt, style: .relative).font(.caption2).foregroundStyle(.tertiary)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .padding(.vertical, 3)
                }
                .listStyle(.sidebar)
            }
        }
        .onAppear { viewModel.send(.onAppear) }
        .alert("エラー", isPresented: errorBinding) {
            Button("OK", role: .cancel) { viewModel.send(.clearError) }
        } message: {
            Text(viewModel.state.errorMessage ?? "不明なエラーです。")
        }
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.state.errorMessage != nil },
            set: { if !$0 { viewModel.send(.clearError) } }
        )
    }
}
