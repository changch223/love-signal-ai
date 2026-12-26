//
//  JuryNews.swift
//  myakuari
//
//  友だちの票が届いたことを、アプリを開いたときに知らせる（通知の許可は求めない）
//

import Foundation

@MainActor
final class JuryNews: ObservableObject {
    static let shared = JuryNews()

    /// 投票ページごとの、いまの票数。端末に残すのは「見た票数」だけ
    @Published private(set) var totals: [String: Int] = [:]
    @Published private var seen: [String: Int]
    private let defaults: UserDefaults
    private let key = "jurySeen"

    init(_ defaults: UserDefaults = .standard) {
        self.defaults = defaults
        seen = defaults.dictionary(forKey: key) as? [String: Int] ?? [:]
    }

    func unseen(_ id: String) -> Int { max(0, (totals[id] ?? 0) - (seen[id] ?? 0)) }

    func markSeen(_ id: String, total: Int) {
        totals[id] = total
        seen[id] = total
        defaults.set(seen, forKey: key)
    }

    func refresh(_ tickets: [JuryTicket],
                 fetch: (JuryTicket) async throws -> JuryVotes = CourtAPI.votes) async {
        let open = tickets.filter(\.isOpen)
        let ids = Set(open.map(\.id))
        // 取り下げたページと期限が切れたページの記録は残さない
        totals = totals.filter { ids.contains($0.key) }
        if seen.contains(where: { !ids.contains($0.key) }) {
            seen = seen.filter { ids.contains($0.key) }
            defaults.set(seen, forKey: key)
        }
        for ticket in open.sorted(by: { $0.expires_at > $1.expires_at }).prefix(5) {
            // つながらないときは、何も言わずに次の機会を待つ
            if let votes = try? await fetch(ticket) { totals[ticket.id] = votes.total }
        }
    }
}
