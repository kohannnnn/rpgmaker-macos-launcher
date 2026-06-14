import SwiftUI

struct LaunchSettingsView: View {
    @ObservedObject var viewModel: LaunchSettingsViewModel

    var body: some View {
        GroupBox("起動設定") {
            Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 10) {
                GridRow {
                    Text("ウィンドウ幅")
                    TextField("幅", value: Binding(
                        get: { viewModel.state.settings.windowWidth },
                        set: { viewModel.send(.windowWidthChanged($0)) }
                    ), format: .number)
                        .frame(width: 100)
                }
                GridRow {
                    Text("ウィンドウ高さ")
                    TextField("高さ", value: Binding(
                        get: { viewModel.state.settings.windowHeight },
                        set: { viewModel.send(.windowHeightChanged($0)) }
                    ), format: .number)
                        .frame(width: 100)
                }
                GridRow {
                    Text("フルスクリーン")
                    Toggle("", isOn: Binding(
                        get: { viewModel.state.settings.fullscreen },
                        set: { viewModel.send(.fullscreenChanged($0)) }
                    ))
                    .labelsHidden()
                }
                GridRow {
                    Text("NW.js")
                    HStack {
                        Text(viewModel.state.settings.customNWJSPath?.path ?? "自動検出")
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .truncationMode(.middle)
                        Spacer()
                        Button("選択…") { viewModel.send(.pickCustomNWJSPath) }
                        if viewModel.state.settings.customNWJSPath != nil {
                            Button("解除") { viewModel.send(.customNWJSPathChanged(nil)) }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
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
