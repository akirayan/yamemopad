# MacBook で iPhone アプリ開発環境を準備する手順

対象： MacBook Air（M5、Apple Silicon）／ macOS 26
作成日： 2026年12月8日

## 現在の状態（2026年12月8日 確認済み）

- Xcode： **未インストール**（`mdfind -name 'Xcode.app'` で見つからず。入っているのは Command Line Tools のみ）
- Swift： Command Line Tools のものが動作（`swift --version` → Apple Swift version 6.4、Target: arm64-apple-macosx26.0）
- 課題： `xcode-select` の向き先が Command Line Tools になっているため、`xcodebuild -version` が次のエラーになる。Xcode を入れて向き先を切り替えるまではこのまま

```
xcode-select: error: tool 'xcodebuild' requires Xcode, but active developer directory '/Library/Developer/CommandLineTools' is a command line tools instance
```

## 手順0： Xcode をインストールする

1. App Store で「Xcode」を検索してインストールする（ダウンロードが数GBあり、時間がかかる。2TB SSD なので容量は問題ない）
2. インストール後、Xcode を一度起動し、追加コンポーネントのインストールを済ませる

## 手順1： 開発ツールの向き先を Xcode に切り替える

```bash
# 現在の向き先を確認（/Library/Developer/CommandLineTools と出るはず）
xcode-select -p

# Xcode 本体に切り替える（管理者パスワードが必要）
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer

# 確認：向き先とバージョンが返ればOK
xcode-select -p
xcodebuild -version
```

期待結果：

- `xcode-select -p` → `/Applications/Xcode.app/Contents/Developer`
- `xcodebuild -version` → Xcode のバージョンとビルド番号が表示される

## 手順2： ライセンス同意と初回セットアップ

```bash
# ライセンスに同意する
sudo xcodebuild -license accept

# 追加コンポーネントをインストールする
xcodebuild -runFirstLaunch
```

※ Xcode を一度起動し、初回ダイアログに従う形でもよい。

## 手順3： Apple ID でサインインする（無料の Personal Team）

1. Xcode を開く
2. メニュー **Xcode > Settings > Accounts**
3. 左下の **+** から Apple ID でサインインする

これで無料の「Personal Team」が使えるようになり、自分の iPhone でアプリを実行できる。

## 手順4： 最初のプロジェクトを作る

1. **File > New > Project**
2. iOS タブで **App** を選ぶ
3. 設定：
   - Product Name： **YaMemoPad**（Yet Another Memo Pad）
   - Team： Personal Team
   - Organization Identifier： 任意の逆ドメイン形式（例： `org.jl1fbd` など、自分だけのもの）。Bundle ID はこの値＋製品名で自動的に決まる
   - Interface： **SwiftUI**
   - Language： **Swift**
   - Storage： None
4. 保存先フォルダを選んで Create

## 手順5： iPhone を実機デバッグできるようにする

1. iPhone を USB ケーブルで Mac に接続し、「このコンピュータを信頼する」を許可する
2. iPhone 側でデベロッパモードを有効にする：
   **設定 > プライバシーとセキュリティ > デベロッパモード** を ON（再起動が入る）
3. Xcode のプロジェクト設定で **Signing & Capabilities** を開き：
   - **Automatically manage signing** にチェック
   - Team に Personal Team を選択

## 手順6： 実機で実行する

1. Xcode 上部の実行先デバイスに、自分の iPhone を選ぶ
2. **Run（⌘R）**
3. 初回のみ、iPhone 側で開発者を信頼する操作が要る場合がある：
   **設定 > 一般 > VPNとデバイス管理** から開発者 App を信頼する
4. iPhone のホーム画面にアプリが現れて起動すれば、環境構築は完了

## 無料の範囲で知っておくこと

- 無料（Personal Team）で実機に入れたアプリは **7日で期限切れ** になる。再度 Run すれば入れ直せる
- App Store での配布や TestFlight には **Apple Developer Program（年 $99）** が必要。自分で開発して自分で使う段階では不要

## 完了チェックリスト

- [ ] `xcode-select -p` が `/Applications/Xcode.app/Contents/Developer` を返す
- [ ] `xcodebuild -version` がエラーなく返る
- [ ] Xcode に Apple ID でサインイン済み（Personal Team が見える）
- [ ] SwiftUI の新規プロジェクトが作れる
- [ ] iPhone のデベロッパモードが ON
- [ ] Hello World 相当の初期アプリが自分の iPhone で起動した

## トラブル対処

- `xcodebuild` が「requires Xcode」と怒る → 手順1の向き先が Command Line Tools に戻っていないか確認する
- 署名エラー（Signing）が出る → 手順3のサインインと、手順5の Team 選択・自動署名を確認する
- iPhone が実行先に出てこない → ケーブルの信頼許可とデベロッパモードを確認する
