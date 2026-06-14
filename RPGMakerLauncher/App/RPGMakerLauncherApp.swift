import SwiftUI

@main
struct RPGMakerLauncherApp: App {
    @StateObject private var environment = AppEnvironment()

    var body: some Scene {
        WindowGroup("RPG Maker MV/MZ Launcher") {
            ContentView(environment: environment)
        }
        .defaultSize(width: 1320, height: 780)
    }
}
