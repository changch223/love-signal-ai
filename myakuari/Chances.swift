//
//  Chances.swift
//  myakuari
//
//  判定できる回数。使う順は 無料 → 広告で得た分 → 購入したチケット
//

import Foundation

enum Chances {
    static let freeKey = "remainingFreeChances"
    static let extraKey = "extraChances"
    static let ticketKey = "ticketChances"
    static let proKey = "isPro"
    static let proUsedKey = "proUsedToday"
    static let proDailyLimit = 20
    static let grantedKey = "grantedTicketTransactions"

    /// 日付が変わっていたら無料回数を1回に戻す
    static func resetDailyIfNeeded(_ d: UserDefaults = .standard, now: Date = Date()) {
        let today = Calendar.current.startOfDay(for: now)
        if let last = d.object(forKey: "lastFreeResetDate") as? Date {
            if Calendar.current.compare(today, to: last, toGranularity: .day) == .orderedDescending {
                d.set(1, forKey: freeKey)
                d.set(0, forKey: proUsedKey)
                d.set(today, forKey: "lastFreeResetDate")
            }
        } else {
            d.set(today, forKey: "lastFreeResetDate")
        }
    }

    /// 判定に成功したときだけ呼ぶ
    static func consume(_ d: UserDefaults = .standard) {
        if d.bool(forKey: proKey), d.integer(forKey: proUsedKey) < proDailyLimit {
            d.set(d.integer(forKey: proUsedKey) + 1, forKey: proUsedKey)
            return
        }
        let free = d.object(forKey: freeKey) as? Int ?? 1
        if free > 0 {
            d.set(free - 1, forKey: freeKey)
        } else if d.integer(forKey: extraKey) > 0 {
            d.set(d.integer(forKey: extraKey) - 1, forKey: extraKey)
        } else if d.integer(forKey: ticketKey) > 0 {
            d.set(d.integer(forKey: ticketKey) - 1, forKey: ticketKey)
        }
    }

    static func grantTickets(_ count: Int, transaction: UInt64, _ d: UserDefaults = .standard) {
        var granted = d.stringArray(forKey: grantedKey) ?? []
        guard !granted.contains(String(transaction)) else { return }
        granted.append(String(transaction))
        d.set(d.integer(forKey: ticketKey) + count, forKey: ticketKey)
        d.set(granted, forKey: grantedKey)
    }
}
