//
//  Sample.swift
//  myakuari
//
//  見本の裁判（架空のトーク）。通信も回数も使わない
//

import Foundation

enum Sample {
    static var lines: [ChatLine] {
        let speakers: [ChatLine.Speaker] = [.them, .me, .them, .me, .them, .them]
        return speakers.enumerated().map { ChatLine(who: $1, text: localized("sample_l\($0 + 1)")) }
    }

    static var verdict: Verdict { verdict(token: nil) }

    private static func verdict(token: String?) -> Verdict {
        Verdict(
            outcome: .mixed, score: 62,
            evidence: [
                .init(message_id: 3, reading: localized("sample_e1"), side: .defense, weight: 3),
                .init(message_id: 5, reading: localized("sample_e2"), side: .prosecution, weight: 3),
                .init(message_id: 6, reading: localized("sample_e3"), side: .defense, weight: 2),
            ],
            defense: [.init(text: localized("sample_d1"), cites: [3]), .init(text: localized("sample_d2"), cites: [6])],
            prosecution: [.init(text: localized("sample_p1"), cites: [5]), .init(text: localized("sample_p2"), cites: [5])],
            ruling: localized("sample_ruling"), next_step: localized("sample_next"), reply: localized("sample_reply"),
            summary: .init(case: localized("sample_case"), defense: localized("sample_jd"), prosecution: localized("sample_jp")),
            jury_token: token)
    }

    #if DEBUG
    static var verdictForJury: Verdict { verdict(token: "fixture") }

    /// 撮影用。画面を作り直しても同じ事件を使う
    @MainActor static let savedCase: CaseFile = {
        let context = CourtDatabase.container.mainContext
        let file = CaseFile(name: localized("sample_name"), hiddenNames: "")
        context.insert(file)
        for (i, score) in [38, 51, 62].enumerated() {
            let v = verdict
            let h = Hearing(lines: lines, verdict: Verdict(
                outcome: v.outcome, score: score, evidence: v.evidence, defense: v.defense, prosecution: v.prosecution,
                ruling: v.ruling, next_step: v.next_step, reply: v.reply, summary: v.summary, jury_token: nil))
            h.date = Date().addingTimeInterval(Double(i - 2) * 5 * 86400)
            context.insert(h)
            h.caseFile = file
        }
        return file
    }()

    /// 票が届いたホーム（COURT_FIXTURE=1 と一緒に使う）
    @MainActor static func showVotes() {
        savedCase.latest?.jury = JuryTicket(id: "fixture", url: Links.store, owner_key: "k",
                                            expires_at: Int(Date().timeIntervalSince1970) + 86400)
        let tickets = savedCase.hearings.compactMap(\.jury)
        Task { await JuryNews.shared.refresh(tickets) }
    }
    #endif
}
