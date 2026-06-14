import SwiftUI

struct GameInfoView: View {
    let game: GameInfo

    var body: some View {
        GroupBox("選択中のゲーム") {
            Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 10) {
                row("ゲーム名", game.title)
                row("フォルダ", game.folderURL.path)
                row("判定結果", game.engine.rawValue)
                row("index.html", game.launchIndexURL.path)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            ForEach(game.warnings, id: \.self) { warning in
                Label(warning, systemImage: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
                    .padding(.top, 8)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func row(_ label: String, _ value: String) -> some View {
        GridRow {
            Text(label)
                .foregroundStyle(.secondary)
            Text(value)
                .textSelection(.enabled)
                .lineLimit(2)
        }
    }
}
