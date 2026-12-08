# YaMemoPad 開発メモ ― 2026年12月8日（初日）

## 今日やったこと

- アイデアの出発点： ダイソーの電子メモパッド（330円）の iPhone アプリ版を自分で作る
- 企画ボード（スペース「アプリアイデア・企画ボード」）を作成し、最初のアイデアとして登録
- アプリ名を **YaMemoPad（Yet Another Memo Pad）** に決定
- GitHub リポジトリ作成： https://github.com/akirayan/yamemopad （public）
- v1 仕様を確定し、雛形コード（ContentView.swift）で実装
- Xcode をインストールし、Simulator（iPhone 17 / iOS 27.2）で v1 の動作を確認
  - 手書き入力 OK、「消去」で全消去 OK、「保存」で写真アプリへの保存 OK
- 見た目を当初の液晶風（薄いグレー地＋濃い線）から、**黒地＋蛍光グリーンの線**に変更して確定

## v1 仕様（確定）

- 全面キャンバス、下部に「消去」「保存」の2ボタンだけ
- PencilKit の手書き入力、筆圧で線の太さが変わる
- 保存先は写真アプリ（キャンバスの地色ごと画像にして保存）
- 色： 背景は黒、線とボタンはグリーン
  - `lcdBackground = UIColor.black`
  - `inkColor = UIColor(red: 0.25, green: 1.0, blue: 0.4, alpha: 1.0)`
- ロック機能は v1 に入れない（後で追加候補）

## 環境まわりで分かったこと

- MacBook Air（M5）には最初 Command Line Tools しか入っておらず、Xcode 本体は未インストールだった（`mdfind -name 'Xcode.app'` で確認）。App Store から Xcode をインストールして解決
- Swift 6.4 / Apple clang 21.0.0（macOS 26）。Mac の `gcc` の実体は clang
- Xcode の向き先（`xcode-select`）は Command Line Tools 側でも CLI 開発はできるが、`xcodebuild` には Xcode 側の指定が必要
- セットアップ手順は別ファイルに整理済み： `2026-12-08-macbook-xcode-setup.md`

## ハマったところと直し方

1. **プロジェクト名が「Untitled Project」になった**
   - テンプレート選択の次の画面で Product Name を入れる。作ってしまった後は、ナビゲータのプロジェクト名をクリックして変更し、関連項目も Rename する
2. **`No such module UIKit`**
   - プロジェクトが iPhone 向けでなかった（Multiplatform 作成になっていた）。iOS タブで App を選び直して作り直した
3. **`Cannot find 'UIColor' in scope` / `DrawingStore does not conform to ObservableObject`**
   - 最近の Xcode は、他モジュール経由で見えていた型が使えず、使うものは全部明示的に import する決まり
   - `import UIKit`（UIColor）と `import Combine`（ObservableObject）を追加して解決
4. **写真への保存ができない**
   - `NSPhotoLibraryAddUsageDescription` が必要。Info タブに「Custom iOS Target Properties」が無かった（Multiplatform ターゲットのため Mac 側の表示になっていた）ので、**Build Settings で `NSPhotoLibraryAddUsageDescription` を検索して値を設定**した
5. **`UIScreen.main` の非推奨警告（iOS 26）**
   - `let scale = canvasView.traitCollection.displayScale` に置き換えて警告解消

## 現在の状態

- v1 は Simulator で完成・動作確認済み（「My 1st App」）
- スクリーンショット： 黒地にグリーンの線、下部にグリーンの「消去」「保存」ボタン

## 残っていること

- [ ] 動く v1 を GitHub にコミット＆プッシュする
- [ ] 実機＋Apple Pencil で、筆圧による線の太さの変化を確認する（Simulator では筆圧は再現できない）
- [ ] スクリーンショットをリポジトリの `docs/` に記念として置く
- [ ] （将来）誤消去防止のロック機能を追加するか検討する
