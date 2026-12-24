//
//  StoreTests.swift
//  myakuariTests
//

import StoreKitTest
import XCTest
@testable import myakuari

@MainActor
final class StoreTests: XCTestCase {
    private var session: SKTestSession!

    override func setUp() async throws {
        session = try SKTestSession(configurationFileNamed: "Products")
        session.resetToDefaultState()
        session.clearTransactions()
        session.disableDialogs = true
        UserDefaults.standard.removeObject(forKey: Chances.ticketKey)
        // テスト用の取引番号は毎回0から始まるので、付与済みの記録も消す
        UserDefaults.standard.removeObject(forKey: Chances.grantedKey)
        UserDefaults.standard.set(false, forKey: Chances.proKey)
        await Store.shared.loadProducts()
    }

    func testTicketsAreGrantedPerPurchaseExactlyOnce() async throws {
        let product = try XCTUnwrap(Store.shared.tickets)
        let first = await Store.shared.buy(product)
        XCTAssertEqual(first, .success)
        try await Task.sleep(for: .seconds(1))
        XCTAssertEqual(UserDefaults.standard.integer(forKey: Chances.ticketKey), 5)
        _ = await Store.shared.buy(product)
        try await Task.sleep(for: .seconds(1))
        XCTAssertEqual(UserDefaults.standard.integer(forKey: Chances.ticketKey), 10)
    }

    func testSubscriptionUnlocksAndExpires() async throws {
        let product = try XCTUnwrap(Store.shared.pro)
        let outcome = await Store.shared.buy(product)
        XCTAssertEqual(outcome, .success)
        XCTAssertTrue(UserDefaults.standard.bool(forKey: Chances.proKey))
        try session.expireSubscription(productIdentifier: Store.proID)
        try await Task.sleep(for: .seconds(1))
        await Store.shared.refreshEntitlement()
        XCTAssertFalse(UserDefaults.standard.bool(forKey: Chances.proKey))
    }
}
