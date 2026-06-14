import Combine

@MainActor
final class LauncherViewModel: ObservableObject {
    @Published private(set) var state: LauncherState

    init(initialState: LauncherState = LauncherState()) {
        state = initialState
    }

    func send(_ action: LauncherAction) {
        switch action {
        case .onAppear:
            state.hasAppeared = true
        case .clearError:
            state.errorMessage = nil
        }
    }
}
