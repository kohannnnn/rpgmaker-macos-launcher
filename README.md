# RPG Maker MV/MZ Launcher for macOS

## 概要

RPG Maker MV/MZ製ゲームをmacOSで起動するためのSwiftUI + NW.jsランチャーです。ゲーム本体は同梱せず、ユーザーが所有するローカルのゲームフォルダを選択して起動します。

## 必要なもの

- macOS 13以降
- Xcode 15以降
- NW.js for macOS

## NW.jsの配置

[NW.js公式サイト](https://nwjs.io/)からmacOS版を入手し、展開した`nwjs.app`を次の場所に配置してください。

```text
Runtime/nwjs/nwjs.app
```

配布用アプリでは、アプリバンドルの`Contents/Resources/nwjs/nwjs.app`も自動検出します。任意の場所に置く場合は、アプリの起動設定にある「NW.js」の「選択…」から指定できます。

探索順は次の通りです。

1. アプリバンドル内の`Contents/Resources/nwjs/nwjs.app`
2. 開発リポジトリ内の`Runtime/nwjs/nwjs.app`
3. 起動設定で指定したパス

## ビルド

`RPGMakerLauncher.xcodeproj`をXcodeで開き、`RPGMakerLauncher`スキームを実行してください。

コア機能のUnit TestはCommand Line Toolsだけでも実行できます。

```bash
swift test
```

## Format / Lint

SwiftFormatを自動整形、SwiftLintをコード品質・命名・危険な書き方の検出に使用します。XcodeのBuild Phaseでは実行しないため、通常のビルドがソースファイルを書き換えることはありません。

初回のみCLIをインストールしてください。

```bash
brew install swiftformat swiftlint
```

自動整形と検査は次のコマンドで実行します。

```bash
make format
make lint
```

`make lint`はファイルを書き換えず、`swiftformat --lint .`と`swiftlint lint`を順に実行します。同じコマンドをGitHub Actionsでも実行します。

## 使い方

1. アプリを起動
2. サイドバーの「ゲームを追加」を押す
3. RPG Maker MV/MZゲームのフォルダを選ぶ
4. ライブラリでゲームを選び、必要ならタイトル、メモ、タグ、サムネイルを編集する
5. ウィンドウサイズやフルスクリーン設定を確認して「ゲームを起動」を押す

直下の`index.html`、またはWindows配布物に含まれる`www/index.html`を検出します。`rpg_*.js`からMV、`rmmz_*.js`からMZを判定します。判定できない場合も、`index.html`があればHTMLゲームとして起動できます。

## 実装済み

- MV/MZ自動判定
- 登録済みゲームを管理するライブラリ
- タイトル、エンジン、フォルダパス、最終プレイ日時の表示
- 総プレイ時間と起動回数の自動記録
- メモ、タグ、サムネイルの編集
- MVの`.rpgmvp`とMZの`.png_`暗号化画像をサムネイル用PNGとして読み込み
- タイトル、パス、メモ、タグを対象とした検索
- 最近プレイ、エンジン、タグによる絞り込み
- タイトル、最近プレイ、プレイ時間、起動回数、追加日による並べ替え
- ウィンドウサイズ指定
- フルスクリーン起動
- NW.jsランタイムの自動検出とカスタム指定
- 日本語や空白を含むパスに対応した一時NW.jsアプリ生成

ライブラリ情報は`~/Library/Application Support/RPGMakerLauncher/GameLibrary.json`に保存します。以前の「最近開いたゲーム」は初回起動時に自動でライブラリへ移行します。サムネイルは同じApplication Support内の`Thumbnails`へコピーするため、元画像を移動しても表示を維持できます。

起動時は`~/Library/Application Support/RPGMakerLauncher/LaunchPackages`に一時NW.jsアプリを作り、ゲームファイルへのリンクと相対パスの`index.html`を使用します。Temporary Directoryを避けることで、RPG Maker MZのGatekeeper Path Randomization判定にも対応します。ゲームフォルダ内の元の`package.json`は変更しません。

汎用macOS版NW.jsが外部パッケージ起動前に出力する、内蔵`app.nw`未配置の非致命的な診断ログは抑制しています。

## Architecture

このアプリはSwiftUIを使ったmacOSアプリです。画面まわりはFeature-basedな軽量MVIで構成しています。

### Layers

- `App`: アプリ起動点、依存関係を組み立てる`AppEnvironment`、ルートView
- `Features`: 画面単位の実装。各FeatureはView / ViewModel / State / Actionを持つ
- `Domain`: UseCaseとドメインサービス。ゲーム検出、起動、ライブラリ操作などを担当
- `Data`: RepositoryとStorage。JSONやUserDefaultsなどの永続化詳細を隠蔽
- `Platform`: macOS、NW.js、Process、ファイル選択など外部環境に依存する処理
- `Core`: 共通モデル、エラー、ユーティリティ
- `SharedUI`: Feature間で再利用する小さなUIコンポーネント

### MVI style

各Featureは次の形を基本とします。

- `State`: 画面の表示状態を表すstruct
- `Action`: ユーザー操作や画面イベントを表すenum
- `ViewModel`: `ObservableObject`で、`@Published private(set) var state`を持ち、`send(_:)`を主要な入口とする
- `View`: Stateを描画し、ボタンやTextFieldの操作をActionへ変換する

ViewModelはStoreやNW.jsを直接扱わず、UseCaseを呼び出します。UseCaseはRepositoryまたはPlatform serviceを利用し、具体的な依存関係は`AppEnvironment`で生成します。

## 対応予定

- NW.jsバージョン切り替え
- 配布向けの署名・公証手順整備
- セキュリティスコープ付きブックマークによるApp Sandbox対応

## 注意

このアプリはゲーム本体を同梱しません。ユーザーが正当に所有しているゲームフォルダをローカルで起動するためのランチャーです。暗号化・DRM回避・再配布を目的としません。
