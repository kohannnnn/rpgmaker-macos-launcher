import SwiftUI

struct GamePickerView: View {
    @ObservedObject var viewModel: GamePickerViewModel
    var label = "ゲームフォルダを選択"
    var systemImage: String?

    var body: some View {
        Button {
            viewModel.send(.pickFolderButtonTapped)
        } label: {
            if let systemImage {
                Label(label, systemImage: systemImage)
            } else {
                Text(label)
            }
        }
        .controlSize(.large)
        .disabled(viewModel.state.isPicking)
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
