//
//  Transcript.swift
//  myakuari
//
//  トークの読み取り（端末内）と、送信前の伏せ字
//

import UIKit
import Vision

enum Transcript {
    static let maxLines = 120
    static let maxCharacters = 11_000
    static let maxLineLength = 400

    // MARK: スクリーンショット → 発言

    /// 文字認識は端末内で行い、画像は送らない
    static func read(_ image: UIImage) async -> [ChatLine] {
        guard let cg = image.cgImage else { return [] }
        let orientation = CGImagePropertyOrientation(image.imageOrientation)
        return await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                let request = VNRecognizeTextRequest()
                request.recognitionLevel = .accurate
                request.usesLanguageCorrection = true
                request.recognitionLanguages = recognitionLanguages
                do {
                    try VNImageRequestHandler(cgImage: cg, orientation: orientation).perform([request])
                } catch {
                    print("❌ OCR: \(error)")
                }
                let pieces = (request.results ?? []).compactMap { o -> TextPiece? in
                    guard let t = o.topCandidates(1).first?.string else { return nil }
                    // Vision は左下原点なので、上からの座標に直す
                    let b = o.boundingBox
                    return TextPiece(text: t, box: CGRect(x: b.minX, y: 1 - b.maxY, width: b.width, height: b.height))
                }
                let tall = image.size.height / max(image.size.width, 1) > 1.7
                continuation.resume(returning: group(pieces, isFullScreen: tall))
            }
        }
    }

    private static var recognitionLanguages: [String] {
        switch Bundle.main.preferredLocalizations.first {
        case "ja":      return ["ja-JP", "en-US"]
        case "zh-Hans": return ["zh-Hans", "en-US"]
        case "zh-Hant": return ["zh-Hant", "en-US"]
        case "ko":      return ["ko-KR", "en-US"]
        case "es":      return ["es-ES", "en-US"]
        case "pt-BR":   return ["pt-BR", "en-US"]
        default:        return ["en-US"]
        }
    }

    struct TextPiece {
        let text: String
        let box: CGRect   // 0...1、左上原点
    }

    /// 近い行をひとつの吹き出しにまとめ、左右の余白から発言者を決める（右 = 自分）
    static func group(_ pieces: [TextPiece], isFullScreen: Bool) -> [ChatLine] {
        let usable = pieces.filter { p in
            if isNoise(p.text) { return false }
            // 端末の画面そのままなら、上のバーと下の入力欄を除く
            if isFullScreen, p.box.midY < 0.10 || p.box.midY > 0.93 { return false }
            return true
        }.sorted { $0.box.minY < $1.box.minY }

        var bubbles: [(text: String, box: CGRect, lastHeight: CGFloat)] = []
        for p in usable {
            if let last = bubbles.last,
               p.box.minY - last.box.maxY < last.lastHeight * 0.55,
               abs(p.box.minX - last.box.minX) < 0.035 {
                let space = last.text.last?.isASCII == true && p.text.first?.isASCII == true ? " " : ""
                bubbles[bubbles.count - 1] = (last.text + space + p.text, last.box.union(p.box), p.box.height)
            } else {
                bubbles.append((p.text, p.box, p.box.height))
            }
        }
        return bubbles.compactMap { b in
            let left = b.box.minX, right = 1 - b.box.maxX
            // 中央の短い文字は日付などの表示
            if abs(left - right) < 0.06, b.box.width < 0.4 { return nil }
            return ChatLine(who: left < right ? .them : .me, text: b.text)
        }
    }

    private static let noise: [NSRegularExpression] = {
        let read = "既読|已读|已讀|Read|Delivered|Seen|送信済み|읽음|안읽음|전송됨|Leído|Visto|Entregado|Enviado|Lida|Lido|Entregue"
        let half = #"午前|午後|上午|下午|오전|오후|AM|PM|[ap]\.?\s?m\.?"#
        return [
        "^(\(read))?\\s*\\d{0,3}\\s*((\(half))\\s*)?\\d{1,2}[:：]\\d{2}(\\s*(\(half)))?\\s*(\(read)|✓+)?$",
        "^(\(read))\\s*\\d{0,3}$",
        #"^(今日|昨日|昨天|今天|Today|Yesterday|오늘|어제|Hoy|Ayer|Hoje|Ontem)$"#,
        // 日付だけの行。「8/3どう？」のような発言は残す
        #"^(\d{4}[./年-]\s?)?\d{1,2}[./月-]\s?\d{1,2}日?\s*([(（].{1,3}[)）]|[月火水木金土日]曜日?|星期.|週.|周.)?$"#,
        #"^(\d{4}년\s?)?\d{1,2}월\s?\d{1,2}일\s*([(（]?[월화수목금토일](요일)?[)）]?)?$"#,
        #"^\d{1,2} de (enero|febrero|marzo|abril|mayo|junio|julio|agosto|sep?tiembre|octubre|noviembre|diciembre|janeiro|fevereiro|março|maio|junho|julho|setembro|outubro|novembro|dezembro)( de \d{4})?$"#,
        ]
    }().map { try! NSRegularExpression(pattern: $0, options: .caseInsensitive) }

    static func isNoise(_ text: String) -> Bool {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if t.isEmpty { return true }
        let range = NSRange(t.startIndex..., in: t)
        return noise.contains { $0.firstMatch(in: t, range: range) != nil }
    }

    // MARK: 貼り付けた文章 → 発言

    /// WhatsApp やカカオトークの書き出しに付く日時を外し、「名前: 本文」にそろえる
    static func unstamped(_ line: String) -> String {
        let time = #"\d{1,2}:\d{2}(:\d{2})?(\s*[AaPp]\.?\s?[Mm]\.?)?"#
        return line
            .replacingOccurrences(of: "^[\\u200E\\u202A]+", with: "", options: .regularExpression)
            // [지수] [오후 3:12] 내용
            .replacingOccurrences(of: #"^\[([^\]]{1,20})\] \[[^\]:]{0,4}"# + time + #"\] (?=.)"#, with: "$1: ", options: .regularExpression)
            // [26/12/26, 15:12:01] Ana: hola ／ 26/12/26 15:12 - Ana: hola ／ 2026년 12월 26일 오후 3:12, 지수 : 내용
            .replacingOccurrences(of: #"^\[?\d{1,4}[./년-][^:\[\]]{0,24}?"# + time + #"(\]\s*|\s+-\s+|,\s+)(?=[^:]{1,20}\s?:\s*\S)"#, with: "", options: .regularExpression)
    }

    /// 「名前: 本文」や、書き出したトーク（時刻⇥名前⇥本文）を読む。最初に出た人を相手とみなす
    static func parse(_ pasted: String) -> [ChatLine] {
        var first: String?
        var out: [ChatLine] = []
        for raw in pasted.components(separatedBy: .newlines) {
            let line = unstamped(raw.trimmingCharacters(in: .whitespaces))
            if isNoise(line) { continue }
            var name: String?, body = line
            let tabs = line.components(separatedBy: "\t")
            if tabs.count >= 3, isNoise(tabs[0]) {
                name = tabs[1]
                body = tabs[2...].joined(separator: " ")
            } else if let i = line.firstIndex(where: { $0 == ":" || $0 == "：" }) {
                let head = line[..<i].trimmingCharacters(in: .whitespaces)
                let tail = line[line.index(after: i)...].trimmingCharacters(in: .whitespaces)
                // 「7:30に駅で」の時刻を、名前の区切りと取り違えない
                let isTime = head.last?.isNumber == true && tail.first?.isNumber == true
                if (1...20).contains(head.count), !tail.isEmpty, !tail.hasPrefix("//"), !isTime {
                    name = head
                    body = tail
                }
            }
            guard !body.isEmpty else { continue }
            if let name {
                if first == nil { first = name }
                out.append(ChatLine(who: name == first ? .them : .me, text: body))
            } else if let last = out.last, first != nil {
                // 名前のない行は、直前の発言の続き
                out[out.count - 1].text = last.text + " " + body
            } else {
                out.append(ChatLine(who: .them, text: body))
            }
        }
        return out
    }

    /// スクロールしながら撮ったスクショの重なりを取り除いて足す
    static func merged(_ lines: [ChatLine], adding found: [ChatLine]) -> [ChatLine] {
        for n in stride(from: min(lines.count, found.count, 40), to: 0, by: -1)
        where zip(lines.suffix(n), found.prefix(n)).allSatisfy({ $0.text == $1.text && $0.who == $1.who }) {
            return lines + found.dropFirst(n)
        }
        return lines + found
    }

    // MARK: 送信の準備

    /// 空の行を除き、新しい発言を優先して上限に収める
    static func fitted(_ lines: [ChatLine]) -> [ChatLine] {
        var total = 0
        var out: [ChatLine] = []
        for line in lines.reversed() {
            let text = line.text.trimmingCharacters(in: .whitespacesAndNewlines)
            if text.isEmpty { continue }
            let clipped = String(text.prefix(maxLineLength))
            // サーバー側は文字をコードポイント数で数える
            total += clipped.unicodeScalars.count
            if out.count == maxLines || total > maxCharacters { break }
            var kept = line
            kept.text = clipped
            out.append(kept)
        }
        return out.reversed()
    }

    static let mask = "〇〇"

    /// 登録した名前、電話番号、メール、URL、@ID を伏せる
    static func masked(_ text: String, names: [String]) -> String {
        var out = text
        for name in names.sorted(by: { $0.count > $1.count }) {
            var pattern = NSRegularExpression.escapedPattern(for: name)
            // 英数字の名前は単語としてだけ伏せる（「K」で「milk」を壊さない）
            // 「mañana」の「ana」のように、アクセント付きの文字に続く場合も単語の途中とみなす
            let word = #"[\p{Latin}0-9]"#
            if name.first.map({ String($0).range(of: word, options: .regularExpression) != nil }) == true { pattern = "(?<!\(word))" + pattern }
            if name.last.map({ String($0).range(of: word, options: .regularExpression) != nil }) == true { pattern += "(?!\(word))" }
            out = out.replacingOccurrences(of: pattern, with: mask, options: [.regularExpression, .caseInsensitive])
        }
        if let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue
                                              | NSTextCheckingResult.CheckingType.phoneNumber.rawValue
                                              | NSTextCheckingResult.CheckingType.address.rawValue) {
            for m in detector.matches(in: out, range: NSRange(out.startIndex..., in: out)).reversed() {
                if let r = Range(m.range, in: out) { out.replaceSubrange(r, with: mask) }
            }
        }
        for pattern in [#"[A-Z0-9._%+-]+@[A-Z0-9.-]+"#, #"@[A-Z0-9_.]{2,}"#, #"\d{2,4}-?\d{3,4}-?\d{4}"#] {
            out = out.replacingOccurrences(of: pattern, with: mask, options: [.regularExpression, .caseInsensitive])
        }
        return out
    }

    /// 「たろう、ジョン」のような入力を名前の一覧にする
    static func names(from text: String) -> [String] {
        text.components(separatedBy: CharacterSet(charactersIn: ",、，\n/"))
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .flatMap { name -> [String] in
                // 「田中 太郎」は、姓だけ・名だけでも伏せる。英語は普通の単語を壊すので分けない
                let parts = name.components(separatedBy: .whitespaces)
                    .filter { $0.count >= 2 && $0.allSatisfy { !$0.isASCII } }
                return parts.count > 1 ? [name] + parts : [name]
            }
    }
}

extension CGImagePropertyOrientation {
    init(_ o: UIImage.Orientation) {
        switch o {
        case .up: self = .up
        case .down: self = .down
        case .left: self = .left
        case .right: self = .right
        case .upMirrored: self = .upMirrored
        case .downMirrored: self = .downMirrored
        case .leftMirrored: self = .leftMirrored
        case .rightMirrored: self = .rightMirrored
        @unknown default: self = .up
        }
    }
}
