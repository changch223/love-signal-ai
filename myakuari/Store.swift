//
//  Store.swift
//  myakuari
//
//  審理チケット（買い切り）と専属弁護人（月額）
//

import StoreKit
import SwiftUI

@MainActor
final class Store: ObservableObject {
    static let shared = Store()

    static let ticketsID = "CHIA.myakuari.tickets5"
    static let proID = "CHIA.myakuari.pro.monthly"
    static let ticketsPerPack = 5

    @Published private(set) var tickets: Product?
    @Published private(set) var pro: Product?
    @Published private(set) var loadFailed = false

    private var updates: Task<Void, Never>?

    private init() {
        // 承認待ち、別端末での購入、更新・返金もここに届く
        updates = Task {
            for await result in Transaction.updates {
                await self.handle(result)
            }
        }
        Task {
            // 前回の起動で完了できなかった購入を反映する
            for await result in Transaction.unfinished { await handle(result) }
            await refreshEntitlement()
            await loadProducts()
        }
    }

    func loadProducts() async {
        do {
            let products = try await Product.products(for: [Self.ticketsID, Self.proID])
            tickets = products.first { $0.id == Self.ticketsID }
            pro = products.first { $0.id == Self.proID }
            loadFailed = products.isEmpty
        } catch {
            loadFailed = true
        }
    }

    enum Outcome { case success, pending, cancelled, failed }

    func buy(_ product: Product) async -> Outcome {
        do {
            switch try await product.purchase() {
            case .success(let result):
                return await handle(result) ? .success : .failed
            case .pending: return .pending
            case .userCancelled: return .cancelled
            @unknown default: return .failed
            }
        } catch {
            return .failed
        }
    }

    func restore() async {
        try? await AppStore.sync()
        await refreshEntitlement()
    }

    @discardableResult
    private func handle(_ result: VerificationResult<StoreKit.Transaction>) async -> Bool {
        guard case .verified(let t) = result else { return false }
        if t.productID == Self.ticketsID, t.revocationDate == nil {
            // 先に付与してから完了にする。同じ取引は二度数えない
            Chances.grantTickets(Self.ticketsPerPack * t.purchasedQuantity, transaction: t.id)
        }
        await t.finish()
        await refreshEntitlement()
        return true
    }

    func refreshEntitlement() async {
        var active = false
        for await result in StoreKit.Transaction.currentEntitlements {
            if case .verified(let t) = result, t.productID == Self.proID, t.revocationDate == nil { active = true }
        }
        UserDefaults.standard.set(active, forKey: Chances.proKey)
    }
}
