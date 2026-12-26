//
//  AdConsent.swift
//  myakuari
//
//  広告を出す前の同意（欧州経済領域・英国・スイス）と、あとから選び直す画面。
//  文面と対象の国は AdMob「プライバシーとメッセージ」で管理する
//

import GoogleMobileAds
import SwiftUI
import UserMessagingPlatform

@MainActor
final class AdConsent: ObservableObject {
    static let shared = AdConsent()

    /// 広告を読み込んでよいか。同意が要らない国では、確認が済みしだい true になる
    @Published private(set) var canRequestAds = false
    /// 設定に「広告のプライバシー設定」を出すか
    @Published private(set) var needsOptions = false

    private var isGathering = false
    private var started = false
    private var info: UMPConsentInformation { .sharedInstance }

    /// 起動ごとに1回呼ぶ。必要な国でだけ同意画面が出る
    func gather() async {
        guard !isGathering, !AdGate.isScreenshot else { return }
        isGathering = true
        defer { isGathering = false }
        do {
            try await info.requestConsentInfoUpdate(with: parameters)
            try await UMPConsentForm.loadAndPresentIfRequired(from: nil)
        } catch {
            // 通信できないときは、前回までの同意があればそれを使う
            print("⚠️ Ad consent: \(error.localizedDescription)")
        }
        update()
        if !canRequestAds { RewardedAdManager.shared.consentUnavailable() }
    }

    func showOptions() async {
        try? await UMPConsentForm.presentPrivacyOptionsForm(from: nil)
        update()
    }

    private func update() {
        needsOptions = info.privacyOptionsRequirementStatus == .required
        canRequestAds = info.canRequestAds
        guard canRequestAds else { return }
        if !started {
            started = true
            MobileAds.shared.start(completionHandler: nil)
        }
        RewardedAdManager.shared.loadRewardedAd()
    }

    private var parameters: UMPRequestParameters {
        let parameters = UMPRequestParameters()
        #if DEBUG
        // 欧州での表示を確かめる。シミュレータだけで効く
        if ProcessInfo.processInfo.environment["AD_GEO"] == "EEA" {
            info.reset()
            let debug = UMPDebugSettings()
            debug.geography = .EEA
            parameters.debugSettings = debug
        }
        #endif
        return parameters
    }
}
