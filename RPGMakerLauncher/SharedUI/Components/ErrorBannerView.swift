import SwiftUI

struct ErrorBannerView: View {
    let message: String
    let onDismiss: () -> Void

    var body: some View {
        HStack {
            Label(message, systemImage: "exclamationmark.triangle.fill")
            Spacer()
            Button("閉じる", action: onDismiss)
        }
        .padding(10)
        .foregroundStyle(.white)
        .background(Color.red.opacity(0.85), in: RoundedRectangle(cornerRadius: 8))
    }
}
