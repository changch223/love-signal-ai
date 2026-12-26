//
//  ShareCards.swift
//  myakuari
//
//  共有する画像（AIの要約か点数だけ。原文、名前、写真は載せない）
//

import SwiftUI
import UIKit

/// 判決のカードを選んで共有する。最初に選ばれているのは、相手のことが何も載らない「ひとこと」
struct VerdictShareSheet: View {
    let verdict: Verdict

    private enum Style: Hashable { case short, full }

    @State private var style = Style.short
    @State private var images: [Style: Image] = [:]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                if verdict.summary != nil {
                    Picker("verdict_share", selection: $style) {
                        Text("share_style_short").tag(Style.short)
                        Text("share_style_full").tag(Style.full)
                    }
                    .pickerStyle(.segmented)
                }
                Text(style == .short ? "share_note_short" : "share_note_full")
                    .font(.system(size: 14)).foregroundColor(Theme.sub).multilineTextAlignment(.center)
                    .frame(minHeight: 38)
                if let image = images[style] {
                    image.resizable().scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .shadow(color: Theme.ink.opacity(0.15), radius: 12, y: 4)
                        .frame(maxHeight: .infinity)
                        .accessibilityLabel(Text(localized("share_title", verdict.score ?? 0)))
                    ShareLink(item: image,
                              preview: SharePreview(localized("share_title", verdict.score ?? 0), image: image)) {
                        PrimaryButtonLabel(title: localized("share_send"))
                    }
                    .accessibilityIdentifier("share_send")
                }
            }
            .padding(20)
            .background(AppBackground())
            .navigationTitle("verdict_share")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("share_close") { dismiss() } }
            }
        }
        .tint(Theme.pinkText)
        .onAppear(perform: render)
    }

    private func render() {
        guard images.isEmpty, let score = verdict.score else { return }
        let title = localized(verdict.titleKey)
        images[.short] = ShareImage.render(ShortShareCard(title: title, score: score))
        if let summary = verdict.summary {
            images[.full] = ShareImage.render(VerdictShareCard(title: title, score: score, summary: summary))
        }
    }
}

enum ShareImage {
    @MainActor static func uiImage(_ card: some View) -> UIImage? {
        // 端末の文字サイズに左右されない、決まった大きさの画像にする
        let renderer = ImageRenderer(content: card.environment(\.dynamicTypeSize, .large))
        renderer.scale = 3
        return renderer.uiImage
    }

    @MainActor static func render(_ card: some View) -> Image? { uiImage(card).map(Image.init(uiImage:)) }
}

/// 判決と点数だけ（SNSに出しやすい縦長）
struct ShortShareCard: View {
    let title: String
    let score: Int

    var body: some View {
        VStack(spacing: 14) {
            Text("share_heading").font(Theme.rounded(16)).foregroundColor(Theme.sub).padding(.top, 20)
            Spacer(minLength: 0)
            Text(title).font(Theme.rounded(28, .heavy)).foregroundColor(Theme.ink).multilineTextAlignment(.center)
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text("\(score)").font(Theme.rounded(124, .heavy))
                Text("%").font(Theme.rounded(44, .heavy))
            }
            .foregroundColor(Theme.pink)
            Text("score_label").font(.system(size: 14, weight: .semibold)).foregroundColor(Theme.sub)
            PulseLine(beats: 3)
                .stroke(Theme.pink, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                .frame(height: 40)
            Text("share_ask").font(Theme.rounded(20)).foregroundColor(Theme.ink)
            Spacer(minLength: 0)
            ShareCardFooter(url: Links.campaign("card_short"))
        }
        .padding(24)
        .frame(width: 360, height: 640)
        .background(LinearGradient(colors: [Theme.bgTop, Theme.bgBottom], startPoint: .top, endPoint: .bottom))
    }
}

/// 両側の主張の要約つき
struct VerdictShareCard: View {
    let title: String
    let score: Int
    let summary: Verdict.Summary

    var body: some View {
        VStack(spacing: 12) {
            Text("share_heading").font(Theme.rounded(15)).foregroundColor(Theme.sub)
            Text(title).font(Theme.rounded(20, .heavy)).foregroundColor(Theme.ink).multilineTextAlignment(.center)
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text("\(score)").font(Theme.rounded(80, .heavy))
                Text("%").font(Theme.rounded(30, .heavy))
            }
            .foregroundColor(Theme.pink)
            side("side_defense", summary.defense, Theme.pinkText)
            side("side_prosecution", summary.prosecution, Theme.navy)
            Spacer(minLength: 0)
            ShareCardFooter(url: Links.campaign("card_full"))
        }
        .padding(24)
        .frame(width: 360, height: 640)
        .background(LinearGradient(colors: [Theme.bgTop, Theme.bgBottom], startPoint: .top, endPoint: .bottom))
    }

    private func side(_ label: LocalizedStringKey, _ text: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label).font(.system(size: 12, weight: .bold)).foregroundColor(color)
            Text(text).font(.system(size: 14)).foregroundColor(Theme.ink).lineLimit(4)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 14).fill(.white))
    }
}

/// 見た人がアプリにたどり着くためのQRコード
struct ShareCardFooter: View {
    let url: URL

    var body: some View {
        HStack(spacing: 12) {
            if let qr = QRCode.image(for: url) {
                Image(uiImage: qr).interpolation(.none).resizable().frame(width: 84, height: 84)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("title_text").font(Theme.rounded(16)).foregroundColor(Theme.ink)
                Text("share_qr").font(.system(size: 12)).foregroundColor(Theme.sub)
            }
            Spacer(minLength: 0)
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 14).fill(.white))
    }
}

enum QRCode {
    static func image(for url: URL) -> UIImage? {
        guard let filter = CIFilter(name: "CIQRCodeGenerator") else { return nil }
        filter.setValue(Data(url.absoluteString.utf8), forKey: "inputMessage")
        filter.setValue("M", forKey: "inputCorrectionLevel")
        guard let out = filter.outputImage?.transformed(by: CGAffineTransform(scaleX: 8, y: 8)),
              let cg = CIContext().createCGImage(out, from: out.extent) else { return nil }
        return UIImage(cgImage: cg)
    }
}
