//
//  myakuariUITests.swift
//  myakuariUITests
//

import XCTest

/// 初めて使う人の流れ。通信は固定の判決に差し替える（COURT_FIXTURE）
final class myakuariUITests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    @MainActor
    private func launch() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        app.launchEnvironment["COURT_FIXTURE"] = "1"
        app.launch()
        return app
    }

    @MainActor
    private func shot(_ name: String) {
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        a.name = name
        a.lifetime = .keepAlways
        add(a)
    }

    @MainActor
    func testFirstTrialFromPastedChatToSavedCase() {
        let app = launch()

        // 見本の裁判は、同意も回数もなしで判決まで見られる
        app.buttons["open_sample"].tap()
        app.buttons["reveal"].tap()
        XCTAssertTrue(app.staticTexts["Verdict: mixed signals"].waitForExistence(timeout: 5))
        app.navigationBars.buttons.firstMatch.tap()

        app.buttons["open_court"].tap()
        let cta = app.buttons["hearing_cta"]
        XCTAssertTrue(cta.waitForExistence(timeout: 5))
        cta.tap()
        XCTAssertTrue(app.staticTexts["Add a chat first. No trial was used."].waitForExistence(timeout: 3))

        app.buttons["paste_button"].tap()
        let editor = app.textViews["paste_editor"]
        XCTAssertTrue(editor.waitForExistence(timeout: 5))
        editor.tap()
        editor.typeText("Them: Free on Saturday?\nMe: Yes!\nThem: Great")
        app.buttons["Add"].tap()
        XCTAssertTrue(app.staticTexts["Is everyone labeled correctly?"].waitForExistence(timeout: 5))
        cta.tap()

        // 18歳以上と答えるまで、送信に進めない
        let agree = app.buttons["consent_agree"]
        XCTAssertTrue(agree.waitForExistence(timeout: 5))
        XCTAssertFalse(agree.isEnabled)
        app.switches["consent_adult"].switches.firstMatch.tap()
        XCTAssertTrue(agree.isEnabled)
        agree.tap()

        XCTAssertTrue(app.buttons["reveal"].waitForExistence(timeout: 10))
        shot("trial")
        app.buttons["reveal"].tap()
        XCTAssertTrue(app.staticTexts["Verdict: mixed signals"].waitForExistence(timeout: 5))
        shot("verdict")

        // カードを選んで共有できる
        let share = app.buttons["share_verdict"]
        for _ in 0..<8 where !share.isHittable { app.swipeUp() }
        share.tap()
        XCTAssertTrue(app.buttons["share_send"].waitForExistence(timeout: 5))
        shot("share_short")
        app.buttons["Full verdict"].tap()
        shot("share_full")
        app.buttons["Close"].tap()

        // 投票ページを作る（まだ票を見ていない状態でホームに戻る）
        let open = app.buttons["jury_open"]
        for _ in 0..<4 where !open.isHittable { app.swipeDown(velocity: .slow) }
        open.tap()
        let publish = app.buttons["jury_publish"]
        XCTAssertTrue(publish.waitForExistence(timeout: 5))
        for _ in 0..<4 where !publish.isHittable { app.swipeUp() }
        publish.tap()
        XCTAssertTrue(app.buttons["Take the page down"].waitForExistence(timeout: 5))
        app.navigationBars.buttons.firstMatch.tap()
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(app.staticTexts["Case files"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["open_sample"].exists)
        shot("home")

        // 起動し直しても事件簿が残り、全画面広告は出ない
        app.terminate()
        app.launch()
        XCTAssertTrue(app.staticTexts["Case files"].waitForExistence(timeout: 5))

        // 票が届いたことがホームに出て、評決を見ると消える
        let news = app.buttons["votes_news"]
        XCTAssertTrue(news.waitForExistence(timeout: 5))
        XCTAssertTrue(news.label.contains("New jury votes: 3"), news.label)
        shot("votes_news")
        news.tap()
        XCTAssertTrue(app.buttons["Refresh votes"].waitForExistence(timeout: 5))
        sleep(2)
        XCTAssertTrue(app.buttons["Refresh votes"].isHittable)
        shot("votes")
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(app.buttons["open_court"].waitForExistence(timeout: 5))
        XCTAssertFalse(news.exists)

        app.navigationBars.buttons["Settings"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["settings_review"].waitForExistence(timeout: 5))
        shot("settings")
    }

    /// レビュー依頼は、共有の画面を開いている間は出ず、閉じて落ち着いてから1回出る
    @MainActor
    func testReviewPromptWaitsUntilSharingIsDone() {
        let app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(en)", "-AppleLocale", "en_US", "-completedHearings", "5", "-remainingFreeChances", "1"]
        app.launchEnvironment["COURT_FIXTURE"] = "1"
        app.launch()
        app.buttons["open_court"].tap()
        app.buttons["paste_button"].tap()
        let editor = app.textViews["paste_editor"]
        XCTAssertTrue(editor.waitForExistence(timeout: 5))
        editor.tap()
        editor.typeText("Them: Free on Saturday?\nMe: Yes!\nThem: Great")
        app.buttons["Add"].tap()
        app.buttons["hearing_cta"].tap()
        let agree = app.buttons["consent_agree"]
        if agree.waitForExistence(timeout: 3) {
            app.switches["consent_adult"].switches.firstMatch.tap()
            agree.tap()
        }
        XCTAssertTrue(app.buttons["reveal"].waitForExistence(timeout: 10))
        app.buttons["reveal"].tap()
        let share = app.buttons["share_verdict"]
        for _ in 0..<8 where !share.isHittable { app.swipeUp() }
        share.tap()

        let later = NSPredicate(format: "label IN {'Not Now', '今はしない'}")
        let inApp = app.buttons.matching(later).firstMatch
        let system = XCUIApplication(bundleIdentifier: "com.apple.springboard").buttons.matching(later).firstMatch
        XCTAssertFalse(inApp.waitForExistence(timeout: 15) || system.exists)
        app.buttons["Close"].tap()
        XCTAssertTrue(inApp.waitForExistence(timeout: 20) || system.exists)
        shot("review_prompt")
    }

    /// 欧州では、広告の前に Google の同意画面が出る。選んだあとは設定から変えられる（通信が必要）
    @MainActor
    func testAdConsentInEurope() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(en)", "-AppleLocale", "en_US", "-hasCompletedAnalysis", "YES"]
        app.launchEnvironment["AD_GEO"] = "EEA"
        app.launch()
        let agree = app.webViews.buttons["Consent"].firstMatch
        XCTAssertTrue(agree.waitForExistence(timeout: 30))
        shot("ad_consent")
        agree.tap()
        XCTAssertTrue(app.buttons["open_court"].waitForExistence(timeout: 10))
        // 同意画面が閉じきるまでは、設定ボタンを押しても届かない
        let settings = app.buttons["Settings"]
        wait(for: [expectation(for: NSPredicate(format: "isHittable == true"), evaluatedWith: settings)], timeout: 15)
        settings.tap()
        let options = app.buttons["settings_ads"]
        XCTAssertTrue(options.waitForExistence(timeout: 10))
        shot("ad_settings")
        options.tap()
        XCTAssertTrue(app.webViews.firstMatch.waitForExistence(timeout: 20))
        shot("ad_options")
    }
}
