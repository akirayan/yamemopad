//  YaMemoPad — ContentView.swift (v1 雛形)
//  ============================================================
//  使い方（Xcode のインストールが終わったら）
//  1. Xcode で SwiftUI の新規プロジェクトを作る
//     （Product Name: YaMemoPad、Interface: SwiftUI、Language: Swift）
//  2. このファイルの中身で、自動生成された ContentView.swift を
//     まるごと置き換える（ファイル名は ContentView.swift のまま）
//  3. プロジェクトの Info に次を追加する：
//     Privacy - Photo Library Additions Usage Description
//     （NSPhotoLibraryAddUsageDescription）
//     値の例：「メモの画像を写真アプリに保存します」
//     ※ これがないと「保存」ボタンで写真への保存が許可されない
//  4. Run（⌘R）。Simulator でも実機でも動く
//
//  v1 仕様（2026-12-08 確定）
//  ・全面キャンバス、下部に「消去」「保存」の2ボタンだけ
//  ・PencilKit の手書き。筆圧で線の太さが変わる
//    （筆圧の確認だけは Simulator ではできず、実機＋Apple Pencil が要る）
//  ・保存は写真アプリへ（キャンバスの地色ごと画像にして保存）
//  ・見た目はダイソーの液晶：薄いグレーがかった地に濃いモノクロの線
//  ・ロック機能は v1 に入れない（後で追加候補）
//
//  注意：このファイルは Xcode がまだ無い環境で書いたため、
//  このままではコンパイル確認はしていない。Xcode でビルドして
//  エラーが出たら、そのまま貼って知らせてほしい。

import SwiftUI
import PencilKit
import UIKit
import Combine

// ダイソーの液晶の色：薄いグレーがかった地
// private let lcdBackground = UIColor(red: 0.87, green: 0.89, blue: 0.86, alpha: 1.0)
// 線の色：濃いモノクロ
// private let inkColor = UIColor(red: 0.12, green: 0.12, blue: 0.12, alpha: 1.0)

private let lcdBackground = UIColor.black
private let inkColor = UIColor(red: 0.25, green: 1.0, blue: 0.4, alpha: 1.0)


// キャンバスを1つだけ持つ入れ物。
// SwiftUI の View は作り直されることがあるので、
// UIKit の PKCanvasView はここに置いて使い回す。
final class DrawingStore: ObservableObject {
    let canvasView = PKCanvasView()

    init() {
        canvasView.drawingPolicy = .anyInput   // 指でも Pencil でも書ける
        canvasView.tool = PKInkingTool(.pen, color: inkColor, width: 4)
        canvasView.backgroundColor = .clear    // 地色は SwiftUI 側で塗る
        canvasView.isOpaque = false
    }
}

// PKCanvasView を SwiftUI の中で使うための橋渡し
struct PencilCanvas: UIViewRepresentable {
    let canvasView: PKCanvasView

    func makeUIView(context: Context) -> PKCanvasView {
        canvasView
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {
        // v1 では SwiftUI 側から変えるものはない
    }
}

// 写真への保存が終わったときの合図を受け取るための小さな役目。
// UIImageWriteToSavedPhotosAlbum は Objective-C の作法で
// 終了を知らせるので、その受け口だけをここに置く。
final class ImageSaver: NSObject {
    var onDone: ((Bool) -> Void)?

    func writeToPhotoAlbum(image: UIImage) {
        UIImageWriteToSavedPhotosAlbum(
            image, self,
            #selector(saveCompleted(_:didFinishSavingWithError:contextInfo:)),
            nil
        )
    }

    @objc func saveCompleted(
        _ image: UIImage,
        didFinishSavingWithError error: Error?,
        contextInfo: UnsafeRawPointer
    ) {
        onDone?(error == nil)
    }
}

struct ContentView: View {
    @StateObject private var store = DrawingStore()
    @State private var showSaveError = false
    private let imageSaver = ImageSaver()  // @State に置く：View が作り直されても同じものを保つ

    @State private var showSaveResult = false
    @State private var saveSucceeded = false

    var body: some View {
        ZStack {
            // 地色：画面いっぱいに塗る
            Color(lcdBackground)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 全面キャンバス
                PencilCanvas(canvasView: store.canvasView)

                // 下部のボタンは2つだけ
                // 下部のボタン：CLEAR は中央、SAVE は右端。小さめに
                ZStack {
                    Button("CLEAR") {
                        store.canvasView.drawing = PKDrawing()
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 22)
                    .background(Color.green)
                    .foregroundStyle(Color.black)
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                    HStack {
                        Spacer()
                        Button("SAVE") {
                            saveDrawing()
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 22)
                        .background(Color.green)
                        .foregroundStyle(Color.black)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
                .font(.body)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color(lcdBackground))
            }
        }
        
        .alert("保存できませんでした", isPresented: $showSaveError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("写真へのアクセスが許可されているか確認してください。")
        }
        
    }

    // 描いた線を、地色ごと1枚の画像にして写真アプリへ保存する
    private func saveDrawing() {
        let canvasView = store.canvasView
        let bounds = canvasView.bounds
        guard bounds.width > 0, bounds.height > 0 else { return }

        let scale = canvasView.traitCollection.displayScale
        // 描いた線だけを画像にする（背景は透明）
        let drawingImage = canvasView.drawing.image(from: bounds, scale: scale)

        // 地色を塗って、その上に線を重ねる
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        let renderer = UIGraphicsImageRenderer(size: bounds.size, format: format)
        let finalImage = renderer.image { context in
            lcdBackground.setFill()
            context.fill(CGRect(origin: .zero, size: bounds.size))
            drawingImage.draw(in: bounds)
        }
        
        imageSaver.onDone = { succeeded in
            DispatchQueue.main.async {
                if !succeeded {
                    showSaveError = true
                }
            }
        }
        
        imageSaver.writeToPhotoAlbum(image: finalImage)
    }
}

#Preview {
    ContentView()
}
