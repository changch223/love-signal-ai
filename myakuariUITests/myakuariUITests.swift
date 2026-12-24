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
        app.navigationBars.buttons.firstMatch.tap()
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(app.staticTexts["Case files"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["open_sample"].exists)
        shot("home")

        // 起動し直しても事件簿が残り、全画面広告は出ない
        app.terminate()
        app.launch()
        XCTAssertTrue(app.staticTexts["Case files"].waitForExistence(timeout: 5))
    }
}
