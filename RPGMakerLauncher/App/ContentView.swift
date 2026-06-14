import SwiftUI

struct ContentView: View {
    let environment: AppEnvironment

    var body: some View {
        LauncherView(
            viewModel: environment.makeLauncherViewModel(),
            environment: environment
        )
    }
}
