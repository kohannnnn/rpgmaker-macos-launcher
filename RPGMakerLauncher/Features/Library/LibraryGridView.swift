import SwiftUI

struct LibraryGridView: View {
    let games: [LibraryGame]
    let selectedGameID: UUID?
    @Binding var searchText: String
    @Binding var sortOption: LibrarySortOption
    let onAddGame: () -> Void
    let onSelect: (UUID) -> Void
    let onLaunch: (UUID) -> Void
    let onRemove: (UUID) -> Void

    private let columns = [GridItem(.adaptive(minimum: 180, maximum: 240), spacing: 16)]

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                    TextField("タイトル、タグ、メモを検索", text: $searchText)
                        .textFieldStyle(.plain)
                }
                .padding(.horizontal, 10)
                .frame(height: 30)
                .background(.quaternary.opacity(0.7), in: RoundedRectangle(cornerRadius: 8))

                Picker("並び順", selection: $sortOption) {
                    ForEach(LibrarySortOption.allCases) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
                .labelsHidden()
                .frame(width: 130)
            }
            .padding()

            Divider()

            if games.isEmpty {
                VStack(spacing: 14) {
                    Image(systemName: "rectangle.stack.badge.plus")
                        .font(.system(size: 44))
                        .foregroundStyle(.secondary)
                    Text(searchText.isEmpty ? "ゲームをライブラリに追加" : "一致するゲームがありません")
                        .font(.title3.bold())
                    Text(searchText.isEmpty
                        ? "RPG Maker MV/MZのゲームフォルダを登録して管理できます。"
                        : "検索語やライブラリフィルタを変更してください。")
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    if searchText.isEmpty {
                        Button("ゲームを追加", systemImage: "plus", action: onAddGame)
                            .buttonStyle(.borderedProminent)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding()
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(games) { game in
                            gameCard(game)
                        }
                    }
                    .padding(16)
                }
            }
        }
        .navigationSplitViewColumnWidth(min: 430, ideal: 620)
    }

    private func gameCard(_ game: LibraryGame) -> some View {
        Button {
            onSelect(game.id)
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                GameThumbnailView(game: game)
                    .frame(height: 118)

                VStack(alignment: .leading, spacing: 7) {
                    HStack {
                        Text(game.title)
                            .font(.headline)
                            .lineLimit(1)
                        Spacer(minLength: 4)
                        EngineBadge(engine: game.engine)
                    }

                    HStack(spacing: 5) {
                        Image(systemName: "clock")
                        Text(PlayTimeFormatter.string(from: game.totalPlayTime))
                        Text("•")
                        Text("\(game.launchCount)回")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)

                    if !game.tags.isEmpty {
                        Text(game.tags.prefix(3).map { "#\($0)" }.joined(separator: "  "))
                            .font(.caption2)
                            .foregroundStyle(.tint)
                            .lineLimit(1)
                    }
                }
                .padding(11)
            }
            .background(.background)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(game.id == selectedGameID ? Color.accentColor : Color.secondary.opacity(0.2), lineWidth: game.id == selectedGameID ? 2 : 1)
            }
            .shadow(color: .black.opacity(0.08), radius: 5, y: 2)
            .contentShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .simultaneousGesture(TapGesture(count: 2).onEnded { onLaunch(game.id) })
        .contextMenu {
            Button("起動") { onLaunch(game.id) }
            Divider()
            Button("ライブラリから削除", role: .destructive) { onRemove(game.id) }
        }
    }
}

struct EngineBadge: View {
    let engine: RPGMakerEngine

    var body: some View {
        Text(engine.rawValue)
            .font(.caption2.bold())
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .foregroundStyle(color)
            .background(color.opacity(0.12), in: Capsule())
    }

    private var color: Color {
        switch engine {
        case .mv: .blue
        case .mz: .purple
        case .unknown: .secondary
        }
    }
}
