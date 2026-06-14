import Foundation

enum LaunchSettingsAction {
    case onAppear
    case windowWidthChanged(Int)
    case windowHeightChanged(Int)
    case fullscreenChanged(Bool)
    case pickCustomNWJSPath
    case customNWJSPathChanged(URL?)
    case save
    case clearError
}
