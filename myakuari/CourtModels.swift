//
//  CourtModels.swift
//  myakuari
//
//  恋の法廷: 発言・判決・事件簿のデータ
//

import Foundation
import SwiftData

struct ChatLine: Codable, Identifiable, Equatable {
    enum Speaker: String, Codable {
        case me, them
        var other: Speaker { self == .me ? .them : .me }
    }

    var id = UUID()
    var who: Speaker
    var text: String
}

struct Verdict: Codable, Equatable {
    struct Statement: Codable, Equatable {
        let text: String
        let cites: [Int]
    }
    struct Evidence: Codable, Equatable {
        enum Side: String, Codable { case defense, prosecution }
        let message_id: Int
        let reading: String
        let side: Side
        let weight: Int
    }
    struct Summary: Codable, Equatable {
        let `case`: String
        let defense: String
        let prosecution: String
    }
    enum Outcome: String, Codable {
        case signal, mixed, unlikely, insufficient
        case stepBack = "step_back"
        case danger, underage

        var allowsRetrial: Bool { self != .danger && self != .underage }
    }

    let outcome: Outcome
    let score: Int?
    let evidence: [Evidence]
    let defense: [Statement]
    let prosecution: [Statement]
    let ruling: String
    let next_step: String
    let reply: String
    let summary: Summary?
    let jury_token: String?

    var titleKey: String { "verdict3_\(outcome.rawValue)" }

    /// 弁護側と検察側を交互に並べた、審理の進行順
    var debate: [(side: Evidence.Side, statement: Statement)] {
        var out: [(side: Evidence.Side, statement: Statement)] = []
        for i in 0..<max(defense.count, prosecution.count) {
            if i < defense.count { out.append((.defense, defense[i])) }
            if i < prosecution.count { out.append((.prosecution, prosecution[i])) }
        }
        return out
    }
}

/// 友だちの陪審に出した事件。key は削除に使う（端末内だけに保存）
struct JuryTicket: Codable, Equatable {
    let id: String
    let url: URL
    let owner_key: String
    let expires_at: Int

    var isOpen: Bool { Date().timeIntervalSince1970 < Double(expires_at) }
}

struct JuryVotes: Codable, Equatable {
    let yes: Int
    let maybe: Int
    let no: Int
    var total: Int { yes + maybe + no }
}

// MARK: - 事件簿（端末内だけに保存）

@Model
final class CaseFile {
    var name: String = ""
    var hiddenNames: String = ""
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    @Relationship(deleteRule: .cascade, inverse: \Hearing.caseFile)
    var hearings: [Hearing] = []

    init(name: String, hiddenNames: String) {
        self.name = name
        self.hiddenNames = hiddenNames
    }

    var sortedHearings: [Hearing] { hearings.sorted { $0.date < $1.date } }
    var latest: Hearing? { hearings.max { $0.date < $1.date } }
    var scores: [Int] { sortedHearings.compactMap(\.score) }
}

@Model
final class Hearing {
    var date: Date = Date()
    var score: Int?
    var linesData: Data = Data()
    var verdictData: Data = Data()
    var juryData: Data?
    var caseFile: CaseFile?

    init(lines: [ChatLine], verdict: Verdict) {
        score = verdict.score
        linesData = (try? JSONEncoder().encode(lines)) ?? Data()
        verdictData = (try? JSONEncoder().encode(verdict)) ?? Data()
    }

    var lines: [ChatLine] { (try? JSONDecoder().decode([ChatLine].self, from: linesData)) ?? [] }
    var verdict: Verdict? { try? JSONDecoder().decode(Verdict.self, from: verdictData) }
    var jury: JuryTicket? {
        get { juryData.flatMap { try? JSONDecoder().decode(JuryTicket.self, from: $0) } }
        set { juryData = newValue.flatMap { try? JSONEncoder().encode($0) } }
    }
}

enum CourtDatabase {
    /// 開けなかったときに起動不能にしない。その回だけメモリ上で動かす
    static let container: ModelContainer = {
        let schema = Schema([Item.self, CaseFile.self, Hearing.self])
        do {
            // 会話の記録はウィジェットとの共有領域に置かず、アプリ専用の領域（2.0 と同じ場所）に保存する
            return try ModelContainer(for: schema, configurations:
                ModelConfiguration(schema: schema, groupContainer: .none))
        } catch {
            print("❌ ModelContainer: \(error)")
            isTemporary = true
            // メモリ上の作成が失敗するのはスキーマ定義の誤りだけ
            return try! ModelContainer(for: schema, configurations:
                ModelConfiguration(schema: schema, isStoredInMemoryOnly: true))
        }
    }()
    private(set) static var isTemporary = false
}
