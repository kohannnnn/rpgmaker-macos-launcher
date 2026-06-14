import Foundation

enum LauncherError: LocalizedError {
    case indexNotFound(URL)
    case runtimeNotFound
    case runtimeExecutableNotFound(URL)
    case invalidWindowSize
    case packageCreationFailed(Error)
    case launchFailed(Error)
    case librarySaveFailed(Error)
    case thumbnailImportFailed(Error)

    var errorDescription: String? {
        switch self {
        case .indexNotFound(let folderURL):
            "選択したフォルダ内に index.html が見つかりません: \(folderURL.path)"
        case .runtimeNotFound:
            "NW.jsランタイムが見つかりません。Runtime/nwjs/nwjs.app に配置するか、起動設定で指定してください。"
        case .runtimeExecutableNotFound(let runtimeURL):
            "NW.jsの実行ファイルが見つかりません: \(runtimeURL.path)"
        case .invalidWindowSize:
            "ウィンドウ幅と高さには1以上の値を指定してください。"
        case .packageCreationFailed(let error):
            "package.json の生成に失敗しました: \(error.localizedDescription)"
        case .launchFailed(let error):
            "NW.jsの起動に失敗しました: \(error.localizedDescription)"
        case .librarySaveFailed(let error):
            "ゲームライブラリの保存に失敗しました: \(error.localizedDescription)"
        case .thumbnailImportFailed(let error):
            "サムネイルの保存に失敗しました: \(error.localizedDescription)"
        }
    }
}
