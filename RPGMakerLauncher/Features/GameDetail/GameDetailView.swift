import SwiftUI

struct GameDetailView: View {
    @StateObject private var viewModel: GameDetailViewModel
    @StateObject private var launchSettingsViewModel: LaunchSettingsViewModel

    init(
        viewModel: GameDetailViewModel,
        launchSettingsViewModel: LaunchSettingsViewModel
    ) {
        _viewModel = StateObject(wrappedValue: viewModel)
        _launchSettingsViewModel = StateObject(wrappedValue: launchSettingsViewModel)
    }

    var body: some View {
        Group {
            if let game = viewModel.state.game {
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        thumbnail(game)
                        titleRow(game)
                        statistics(game)
                        gameInformation(game)
                        metadataEditor

                        DisclosureGroup("起動設定") {
                            LaunchSettingsView(viewModel: launchSettingsViewModel)
                                .padding(.top, 8)
                        }

                        HStack {
                            Button("ライブラリから削除", role: .destructive) {
                                viewModel.send(.deleteRequested)
                            }
                            Spacer()
                            Button("ゲームを起動", systemImage: "play.fill") {
                                viewModel.send(.launch)
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.large)
                            .disabled(viewModel.state.isLaunching)
                        }
                    }
                    .padding(20)
                }
            } else {
                EmptyStateView(
                    systemImage: "gamecontroller",
                    title: "ゲームを選択してください",
                    message: "ライブラリのカードを選ぶと詳細を編集できます。"
                )
            }
        }
        .navigationSplitViewColumnWidth(min: 330, ideal: 390, max: 480)
        .alert("ライブラリから削除しますか？", isPresented: deleteBinding) {
            Button("削除", role: .destructive) { viewModel.send(.deleteConfirmed) }
            Button("キャンセル", role: .cancel) { viewModel.send(.deleteCancelled) }
        } message: {
            Text("ゲーム本体のフォルダは削除されません。")
        }
        .alert("エラー", isPresented: errorBinding) {
            Button("OK", role: .cancel) { viewModel.send(.clearError) }
        } message: {
            Text(viewModel.state.errorMessage ?? "不明なエラーです。")
        }
    }

    private func thumbnail(_ game: LibraryGame) -> some View {
        ZStack(alignment: .bottomTrailing) {
            GameThumbnailView(game: game)
                .frame(height: 190)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            Button("画像を変更", systemImage: "photo") {
                viewModel.send(.pickThumbnail)
            }
            .buttonStyle(.bordered)
            .padding(10)
        }
    }

    private func titleRow(_ game: LibraryGame) -> some View {
        HStack(alignment: .firstTextBaseline) {
            TextField("ゲームタイトル", text: Binding(
                get: { viewModel.state.title },
                set: { viewModel.send(.titleChanged($0)) }
            ))
            .font(.title2.bold())
            .textFieldStyle(.plain)
            EngineBadge(engine: game.engine)
        }
    }

    private func statistics(_ game: LibraryGame) -> some View {
        HStack(spacing: 10) {
            statCard("プレイ時間", PlayTimeFormatter.string(from: game.totalPlayTime), icon: "timer")
            statCard("起動回数", "\(game.launchCount)回", icon: "play.circle")
        }
    }

    private func gameInformation(_ game: LibraryGame) -> some View {
        GroupBox("ゲーム情報") {
            Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 9) {
                infoRow("最終プレイ", game.lastPlayedAt?.formatted(date: .abbreviated, time: .shortened) ?? "未プレイ")
                infoRow("登録日", game.addedAt.formatted(date: .abbreviated, time: .omitted))
                infoRow("フォルダ", game.folderURL.path)
                infoRow("index.html", game.launchIndexURL.path)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button("Finderで表示", systemImage: "folder") { viewModel.send(.openFolder) }
                .padding(.top, 8)
        }
    }

    private var metadataEditor: some View {
        GroupBox("メモとタグ") {
            VStack(alignment: .leading, spacing: 10) {
                TextEditor(text: Binding(
                    get: { viewModel.state.note },
                    set: { viewModel.send(.noteChanged($0)) }
                ))
                .font(.body)
                .frame(minHeight: 84)
                .overlay { RoundedRectangle(cornerRadius: 6).stroke(Color.secondary.opacity(0.25)) }
                TextField("タグ（カンマ区切り）", text: Binding(
                    get: { viewModel.state.tagsText },
                    set: { viewModel.send(.tagsChanged($0)) }
                ))
                HStack {
                    Spacer()
                    Button("変更を保存") { viewModel.send(.saveMetadata) }
                        .buttonStyle(.bordered)
                }
            }
        }
    }

    private func statCard(_ label: String, _ value: String, icon: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon).font(.title3).foregroundStyle(.tint)
            VStack(alignment: .leading, spacing: 2) {
                Text(label).font(.caption).foregroundStyle(.secondary)
                Text(value).font(.headline)
            }
            Spacer()
        }
        .padding(11)
        .frame(maxWidth: .infinity)
        .background(.quaternary.opacity(0.45), in: RoundedRectangle(cornerRadius: 10))
    }

    private func infoRow(_ label: String, _ value: String) -> some View {
        GridRow {
            Text(label).foregroundStyle(.secondary)
            Text(value).lineLimit(2).truncationMode(.middle).textSelection(.enabled)
        }
    }

    private var deleteBinding: Binding<Bool> {
        Binding(
            get: { viewModel.state.showsDeleteConfirmation },
            set: { if !$0 { viewModel.send(.deleteCancelled) } }
        )
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.state.errorMessage != nil },
            set: { if !$0 { viewModel.send(.clearError) } }
        )
    }
}
