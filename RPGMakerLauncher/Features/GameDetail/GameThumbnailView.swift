import AppKit
import SwiftUI

struct GameThumbnailView: View {
    let game: LibraryGame

    var body: some View {
        Group {
            if let thumbnailURL = game.thumbnailURL,
               let image = NSImage(contentsOf: thumbnailURL)
            {
                Image(nsImage: image)
                    .resizable()
                    .scaledToFill()
                    .id(thumbnailURL)
            } else {
                ZStack {
                    LinearGradient(
                        colors: gradientColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    Image(systemName: "gamecontroller.fill")
                        .font(.system(size: 44, weight: .medium))
                        .foregroundStyle(.white.opacity(0.88))
                }
            }
        }
        .clipped()
    }

    private var gradientColors: [Color] {
        switch game.engine {
        case .mv:
            [.indigo, .blue]
        case .mz:
            [.purple, .pink]
        case .unknown:
            [.gray, .secondary]
        }
    }
}
