import SwiftUI

struct LibrarySidebarView: View {
    let games: [LibraryGame]
    let tags: [String]
    @Binding var selection: LibraryFilter?
    let onAddGame: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("RPG Maker Library")
                    .font(.headline)
                Spacer()
                Button("追加", systemImage: "plus", action: onAddGame)
                    .labelStyle(.iconOnly)
            }
            .padding()

            List(selection: $selection) {
                Section("ライブラリ") {
                    sidebarRow("すべてのゲーム", icon: "square.grid.2x2", count: games.count)
                        .tag(LibraryFilter.all)
                    sidebarRow("最近プレイ", icon: "clock", count: games.count(where: { $0.lastPlayedAt != nil }))
                        .tag(LibraryFilter.recent)
                }

                Section("エンジン") {
                    engineRow(.mv)
                    engineRow(.mz)
                    engineRow(.unknown)
                }

                if !tags.isEmpty {
                    Section("タグ") {
                        ForEach(tags, id: \.self) { tag in
                            sidebarRow(tag, icon: "tag", count: games.count(where: { $0.tags.contains(tag) }))
                                .tag(LibraryFilter.tag(tag))
                        }
                    }
                }
            }
            .listStyle(.sidebar)
        }
        .navigationSplitViewColumnWidth(min: 190, ideal: 220, max: 280)
    }

    private func engineRow(_ engine: RPGMakerEngine) -> some View {
        sidebarRow(
            engine.rawValue,
            icon: "cpu",
            count: games.count(where: { $0.engine == engine })
        )
        .tag(LibraryFilter.engine(engine))
    }

    private func sidebarRow(_ title: String, icon: String, count: Int) -> some View {
        HStack {
            Label(title, systemImage: icon)
            Spacer()
            Text("\(count)")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}
