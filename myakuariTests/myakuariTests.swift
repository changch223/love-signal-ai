//
//  myakuariTests.swift
//  myakuariTests
//

import SwiftData
import UIKit
import XCTest
@testable import myakuari

final class ChancesTests: XCTestCase {
    private var d: UserDefaults!

    override func setUp() {
        d = UserDefaults(suiteName: "ChancesTests")
        d.removePersistentDomain(forName: "ChancesTests")
    }

    func testOrderIsFreeThenAdThenTicket() {
        d.set(1, forKey: Chances.extraKey)
        d.set(1, forKey: Chances.ticketKey)
        Chances.consume(d)
        XCTAssertEqual(d.integer(forKey: Chances.freeKey), 0)
        XCTAssertEqual(d.integer(forKey: Chances.extraKey), 1)
        Chances.consume(d)
        XCTAssertEqual(d.integer(forKey: Chances.extraKey), 0)
        XCTAssertEqual(d.integer(forKey: Chances.ticketKey), 1)
        Chances.consume(d)
        Chances.consume(d)
        XCTAssertEqual(d.integer(forKey: Chances.ticketKey), 0)
    }

    func testSameTransactionIsGrantedOnce() {
        Chances.grantTickets(5, transaction: 7, d)
        Chances.grantTickets(5, transaction: 7, d)
        Chances.grantTickets(5, transaction: 8, d)
        XCTAssertEqual(d.integer(forKey: Chances.ticketKey), 10)
    }

    func testProUsesItsOwnLimitFirst() {
        d.set(true, forKey: Chances.proKey)
        for _ in 0..<Chances.proDailyLimit { Chances.consume(d) }
        XCTAssertNil(d.object(forKey: Chances.freeKey))
        Chances.consume(d)
        XCTAssertEqual(d.integer(forKey: Chances.freeKey), 0)
        XCTAssertNotNil(d.object(forKey: Chances.freeKey))
    }

    func testNewDayRestoresFreeAndKeepsTickets() {
        let now = Date()
        Chances.resetDailyIfNeeded(d, now: now)
        d.set(3, forKey: Chances.ticketKey)
        Chances.consume(d)
        Chances.resetDailyIfNeeded(d, now: now)
        XCTAssertEqual(d.integer(forKey: Chances.freeKey), 0)
        Chances.resetDailyIfNeeded(d, now: now.addingTimeInterval(86400))
        XCTAssertEqual(d.integer(forKey: Chances.freeKey), 1)
        XCTAssertEqual(d.integer(forKey: Chances.ticketKey), 3)
    }
}

final class TranscriptTests: XCTestCase {
    private func piece(_ t: String, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat) -> Transcript.TextPiece {
        .init(text: t, box: CGRect(x: x, y: y, width: w, height: 0.02))
    }

    func testSidesBubblesAndNoise() {
        let out = Transcript.group([
            piece("9:41", 0.05, 0.02, 0.1),
            piece("昨日", 0.45, 0.15, 0.1),
            piece("この前のカフェ、すごく", 0.15, 0.20, 0.45),
            piece("よかった！", 0.15, 0.225, 0.2),
            piece("また行こう", 0.65, 0.30, 0.28),
            piece("既読 12:34", 0.52, 0.31, 0.1),
        ], isFullScreen: true)
        XCTAssertEqual(out.map(\.text), ["この前のカフェ、すごくよかった！", "また行こう"])
        XCTAssertEqual(out.map(\.who), [.them, .me])
    }

    func testParseNamedExportedAndPlain() {
        let named = Transcript.parse("相手: 土曜ひま？\n自分：空いてる\nよ！")
        XCTAssertEqual(named.map(\.who), [.them, .me])
        XCTAssertEqual(named[1].text, "空いてる よ！")
        let exported = Transcript.parse("2026/12/20(土)\n12:34\tK\tやあ\n12:35\tわたし\tおはよう")
        XCTAssertEqual(exported.map(\.text), ["やあ", "おはよう"])
        XCTAssertEqual(exported.map(\.who), [.them, .me])
        XCTAssertEqual(Transcript.parse("https://example.com/a").first?.text, "https://example.com/a")
    }

    /// 韓国・中南米・ブラジルで使われるトークの書き出しと、画面の時刻や既読
    func testParseExportsFromOtherCountries() {
        let exports = [
            "[지수] [오후 3:12] 언제 시간 돼?\n[민호] [오후 3:15] 토요일 7:30 어때?",
            "2026년 12월 26일 오후 3:12, 지수 : 언제 시간 돼?\n2026년 12월 26일 오후 3:15, 민호 : 토요일 7:30 어때?",
            "[26/12/26, 15:12:01] Ana: ¿Cuándo puedes?\n[26/12/26, 15:15:40] Leo: ¿El sábado a las 7:30?",
            "26/12/2026 15:12 - Ana: Quando você pode?\n26/12/2026 15:15 - Leo: Sábado 7:30?",
            "[12/26/26, 3:12:01 PM] Ana: When?\n[12/26/26, 3:15:40 PM] Leo: Saturday 7:30?",
        ]
        for text in exports {
            let lines = Transcript.parse(text)
            XCTAssertEqual(lines.map(\.who), [.them, .me], text)
            XCTAssertTrue(lines.last?.text.contains("7:30") == true, text)
            XCTAssertFalse(lines.contains { $0.text.contains("Ana") || $0.text.contains("지수") || $0.text.contains("15:1") }, text)
        }
        for t in ["오후 3:12", "읽음", "어제", "2026년 12월 26일 토요일", "3:12 p. m.", "Leído", "Visto 15:12", "26 de diciembre de 2026", "Ontem", "15:12 ✓✓"] {
            XCTAssertTrue(Transcript.isNoise(t), t)
        }
        for t in ["12월 26일 어때?", "오늘 뭐해?", "Hoy no puedo", "Visto bueno", "26/12 ¿puedes?", "Ayer te vi"] {
            XCTAssertFalse(Transcript.isNoise(t), t)
        }
    }

    func testMasking() {
        let out = Transcript.masked("田中さん 090-1234-5678 a.b@example.com https://x.com/abc @k_love 太郎",
                                    names: ["田中", "太郎"])
        for secret in ["田中", "太郎", "1234", "example", "x.com", "k_love"] {
            XCTAssertFalse(out.contains(secret), secret)
        }
        XCTAssertEqual(Transcript.masked("土曜の3時に会おう", names: []), "土曜の3時に会おう")
        XCTAssertEqual(Transcript.names(from: "たろう、 ジョン,,"), ["たろう", "ジョン"])
    }

    func testMaskingKeepsWordsIntact() {
        XCTAssertEqual(Transcript.masked("I like milk, ok K?", names: ["K"]), "I like milk, ok 〇〇?")
        XCTAssertEqual(Transcript.masked("Kenさん、田中さん", names: Transcript.names(from: "Ken、田中 太郎")), "〇〇さん、〇〇さん")
        XCTAssertEqual(Transcript.masked("Mañana veo a Ana y a José", names: ["Ana", "José"]), "Mañana veo a 〇〇 y a 〇〇")
        XCTAssertEqual(Transcript.masked("지민이랑 갈게", names: ["지민"]), "〇〇이랑 갈게")
        let sentence = "I can pick you up from the station after work"
        XCTAssertEqual(Transcript.masked(sentence, names: Transcript.names(from: "The guy from work")), sentence)
    }

    func testPlansWithDatesAndTimesAreKept() {
        for text in ["8/3どう？", "8/3行ける", "12/24ひま？", "7:30に駅で"] {
            XCTAssertFalse(Transcript.isNoise(text), text)
        }
        for text in ["2026/12/20(土)", "12月20日", "2026.12.20 日曜日", "既読 12:34", "午後 3:05"] {
            XCTAssertTrue(Transcript.isNoise(text), text)
        }
        let out = Transcript.parse("Them: free?\nMe: yes\nThem: ok\nThem: meet at 7:30")
        XCTAssertEqual(out.last?.text, "meet at 7:30")
        XCTAssertEqual(out.last?.who, .them)
        XCTAssertEqual(Transcript.parse("土曜19:30に駅で").first?.text, "土曜19:30に駅で")
    }

    func testOverlappingScreenshotsAreMergedOnce() {
        func l(_ t: String) -> ChatLine { ChatLine(who: .them, text: t) }
        let out = Transcript.merged([l("a"), l("b"), l("c")], adding: [l("b"), l("c"), l("d")])
        XCTAssertEqual(out.map(\.text), ["a", "b", "c", "d"])
        XCTAssertEqual(Transcript.merged(out, adding: []).count, 4)
    }

    func testFittedKeepsNewestWithinLimits() {
        let many = (0..<200).map { ChatLine(who: .them, text: "\($0)") } + [ChatLine(who: .me, text: "  ")]
        let out = Transcript.fitted(many)
        XCTAssertEqual(out.count, Transcript.maxLines)
        XCTAssertEqual(out.last?.text, "199")
        let long = Transcript.fitted((0..<100).map { _ in ChatLine(who: .me, text: String(repeating: "あ", count: 900)) })
        XCTAssertLessThanOrEqual(long.map { $0.text.unicodeScalars.count }.reduce(0, +), Transcript.maxCharacters)
    }

    /// 端末内の文字認識を、実際の画像で確かめる
    func testReadsRenderedJapaneseChat() async {
        let size = CGSize(width: 1170, height: 2532)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(size: size, format: format).image { ctx in
            UIColor(red: 0.55, green: 0.67, blue: 0.85, alpha: 1).setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
            func bubble(_ t: String, x: CGFloat, y: CGFloat, w: CGFloat, color: UIColor) {
                color.setFill()
                UIBezierPath(roundedRect: CGRect(x: x, y: y, width: w, height: 120), cornerRadius: 40).fill()
                (t as NSString).draw(at: CGPoint(x: x + 36, y: y + 32),
                                     withAttributes: [.font: UIFont.systemFont(ofSize: 46), .foregroundColor: UIColor.black])
            }
            bubble("この前は楽しかった", x: 150, y: 500, w: 520, color: .white)
            bubble("また行こうね", x: 740, y: 700, w: 380, color: .green)
            bubble("いつ空いてる？", x: 150, y: 900, w: 420, color: .white)
        }
        let out = await Transcript.read(image)
        XCTAssertEqual(out.map(\.who), [.them, .me, .them], "\(out)")
        XCTAssertTrue(out.first?.text.contains("楽しかった") ?? false, "\(out)")
    }
}

final class CourtTests: XCTestCase {
    func testDecodesServerResponse() throws {
        let json = """
        {"outcome":"step_back","score":null,"evidence":[{"message_id":2,"reading":"r","side":"prosecution","weight":3}],
        "defense":[{"text":"d","cites":[1]}],"prosecution":[{"text":"p","cites":[2]},{"text":"q","cites":[1,2]}],
        "ruling":"x","next_step":"y","reply":"","summary":null,"jury_token":null}
        """
        let v = try JSONDecoder().decode(Verdict.self, from: Data(json.utf8))
        XCTAssertEqual(v.outcome, .stepBack)
        XCTAssertNil(v.score)
        XCTAssertEqual(v.debate.map(\.statement.text), ["d", "p", "q"])
    }

    func testRequestIsMaskedAndKeepsNumbering() {
        let lines = [ChatLine(who: .them, text: "田中だよ"), ChatLine(who: .me, text: "うん")]
        let body = CourtAPI.trialBody(lines: lines, names: ["田中"], note: "田中さんと会った", previousScore: 40)
        let messages = body["messages"] as! [[String: String]]
        XCTAssertEqual(messages.map { $0["who"] }, ["them", "me"])
        XCTAssertFalse("\(body)".contains("田中"))
        XCTAssertEqual(lines.cited(1)?.text, "田中だよ")
        XCTAssertNil(lines.cited(0))
        XCTAssertNil(lines.cited(3))
    }

    @MainActor
    func testCaseStoresHearingsAndCascades() throws {
        let schema = Schema([Item.self, CaseFile.self, Hearing.self])
        let container = try ModelContainer(for: schema, configurations:
            ModelConfiguration(schema: schema, isStoredInMemoryOnly: true))
        let context = container.mainContext
        let file = CaseFile(name: "K", hiddenNames: "")
        context.insert(file)
        let hearing = Hearing(lines: Sample.lines, verdict: Sample.verdict)
        context.insert(hearing)
        hearing.caseFile = file
        try context.save()
        XCTAssertEqual(file.latest?.verdict, Sample.verdict)
        XCTAssertEqual(file.scores, [62])
        context.delete(file)
        try context.save()
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Hearing>()), 0)
    }

    func testReviewIsAskedOncePerVersionFromSecondTrial() {
        XCTAssertFalse(ReviewPrompt.isDue(completed: 1, askedVersion: "", version: "3.2"))
        XCTAssertTrue(ReviewPrompt.isDue(completed: 2, askedVersion: "", version: "3.2"))
        XCTAssertTrue(ReviewPrompt.isDue(completed: 9, askedVersion: "3.1", version: "3.2"))
        XCTAssertFalse(ReviewPrompt.isDue(completed: 9, askedVersion: "3.2", version: "3.2"))
    }

    @MainActor
    func testVotesAreNewUntilSeenAndForgottenWhenClosed() async {
        let d = UserDefaults(suiteName: "JuryNewsTests")!
        d.removePersistentDomain(forName: "JuryNewsTests")
        func ticket(_ id: String, _ seconds: Double) -> JuryTicket {
            JuryTicket(id: id, url: Links.store, owner_key: "k", expires_at: Int(Date().timeIntervalSince1970 + seconds))
        }
        let a = ticket("a", 999), old = ticket("old", -1)
        var asked: [String] = []
        func three(_ t: JuryTicket) async throws -> JuryVotes { asked.append(t.id); return JuryVotes(yes: 2, maybe: 1, no: 0) }

        let news = JuryNews(d)
        await news.refresh([a, old], fetch: three)
        XCTAssertEqual(asked, ["a"])
        XCTAssertEqual(news.unseen("a"), 3)
        news.markSeen("a", total: 3)
        XCTAssertEqual(news.unseen("a"), 0)

        // 起動し直しても、見た票は新着にならない。増えた分だけ知らせる
        let again = JuryNews(d)
        await again.refresh([a]) { _ in JuryVotes(yes: 3, maybe: 1, no: 1) }
        XCTAssertEqual(again.unseen("a"), 2)
        // つながらないときに消えたり増えたりしない
        await again.refresh([a]) { _ in throw CourtAPI.Failure.network }
        XCTAssertEqual(again.unseen("a"), 2)
        await again.refresh([], fetch: three)
        XCTAssertEqual(d.dictionary(forKey: "jurySeen")?.count, 0)
    }

    /// 縮小されて届いた画像でも、QRコードからアプリのページに行けること
    @MainActor
    func testEveryShareCardHasAReadableQRCode() throws {
        let v = Sample.verdict
        let cards: [(String, UIImage?)] = [
            ("card_short", ShareImage.uiImage(ShortShareCard(title: "t", score: 62))),
            ("card_full", ShareImage.uiImage(VerdictShareCard(title: "t", score: 62, summary: v.summary!))),
            ("card_photo", ShareImage.uiImage(ShareCard(score: 82, verdict: "v", reason: String(repeating: "あ", count: 300)))),
        ]
        let detector = CIDetector(ofType: CIDetectorTypeQRCode, context: nil, options: [CIDetectorAccuracy: CIDetectorAccuracyHigh])!
        for (name, image) in cards {
            let full = try XCTUnwrap(image, name)
            let size = CGSize(width: full.size.width * 2, height: full.size.height * 2)
            let format = UIGraphicsImageRendererFormat(); format.scale = 1
            let small = UIGraphicsImageRenderer(size: size, format: format).image { _ in full.draw(in: CGRect(origin: .zero, size: size)) }
            let found = detector.features(in: CIImage(image: small)!).compactMap { ($0 as? CIQRCodeFeature)?.messageString }
            XCTAssertEqual(found, [Links.campaign(name).absoluteString], name)
        }
    }

    func testEveryLanguageHasTheSameKeysAndPlaceholders() throws {
        var tables: [String: [String: String]] = [:]
        for l in ["ja", "en", "zh-Hans", "zh-Hant", "ko", "es", "pt-BR"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: l))
            tables[l] = try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
        }
        func holes(_ s: String) -> Int { s.components(separatedBy: "%d").count + s.components(separatedBy: "%@").count }
        let ja = tables["ja"]!
        for (l, table) in tables {
            XCTAssertEqual(Set(ja.keys).symmetricDifference(table.keys), [], l)
            for (key, value) in table { XCTAssertEqual(holes(value), holes(ja[key] ?? ""), "\(l) \(key)") }
        }
    }
}
