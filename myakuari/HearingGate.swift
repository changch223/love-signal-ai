//
//  HearingGate.swift
//  myakuari
//
//  判定ボタンと、その手前の確認（入力・同意・回数・広告）。写真の判定と法廷で共通
//

import SwiftUI

struct HearingGate: View {
    let titleKey: String
    /// 入力が足りなければ false。回数や広告より先に確かめる
    let validate: () -> Bool
    /// consumesChance: 成功したときに回数を減らすか
    let run: (_ consumesChance: Bool) -> Void
    let onError: (_ key: String) -> Void

    @AppStorage(Chances.freeKey)     private var free = 1
    @AppStorage(Chances.extraKey)    private var extra = 0
    @AppStorage(Chances.ticketKey)   private var tickets = 0
    @AppStorage(Chances.proKey)      private var isPro = false
    @AppStorage(Chances.proUsedKey)  private var proUsed = 0
    @AppStorage(ConsentView.key)     private var consented = false

    @ObservedObject private var ads = RewardedAdManager.shared
    @State private var showConsent = false
    @State private var showPaywall = false
    @State private var agreedInSheet = false

    enum Mode { case pro, free, extra, watchAd, adLoading, adFailed, noAd }

    private var mode: Mode {
        if isPro && proUsed < Chances.proDailyLimit { return .pro }
        if free > 0 { return .free }
        if extra + tickets > 0 { return .extra }
        switch ads.status {
        case .ready:   return .watchAd
        case .noFill:  return .noAd
        case .loading: return .adLoading
        case .failed:  return .adFailed
        }
    }

    private var title: String {
        switch mode {
        case .pro, .free, .extra: return localized(titleKey)
        case .watchAd:   return localized("cta_ad")
        case .adLoading: return localized("cta_ad_loading")
        case .adFailed:  return localized("cta_ad_failed")
        case .noAd:      return localized("cta_no_ad")
        }
    }

    private var subtitle: String? {
        switch mode {
        case .pro:       return localized("cta_pro_sub", Chances.proDailyLimit - proUsed)
        case .free:      return localized("cta_free_sub", free)
        case .extra:     return localized("cta_extra_sub", extra + tickets)
        case .watchAd:   return localized("cta_ad_sub")
        case .adLoading: return localized("cta_ad_loading_sub")
        case .adFailed:  return localized("cta_ad_failed_sub")
        case .noAd:      return nil
        }
    }

    var body: some View {
        VStack(spacing: 10) {
            Button {
                ButtonSoundPlayer.playSound()
                tap()
            } label: {
                PrimaryButtonLabel(title: title, subtitle: subtitle, enabled: mode != .adLoading)
            }
            .disabled(mode == .adLoading)
            .accessibilityIdentifier("hearing_cta")

            if !isPro {
                HStack(spacing: 20) {
                    if ads.status == .ready, mode == .free || mode == .extra, !AdGate.isScreenshot {
                        Button(LocalizedStringKey("gate_watch_ad")) { watchAdForExtraChance() }
                    }
                    Button(LocalizedStringKey("gate_more")) { showPaywall = true }
                }
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Theme.pinkText)
                .frame(minHeight: 32)
            }

            AdBanner()
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background(Theme.bgBottom.ignoresSafeArea(edges: .bottom))
        .sheet(isPresented: $showConsent, onDismiss: {
            // シートが閉じてから広告表示・判定に進む
            if agreedInSheet {
                agreedInSheet = false
                start()
            }
        }) {
            ConsentView { agreedInSheet = true }
        }
        .sheet(isPresented: $showPaywall) { PaywallView() }
        .onAppear {
            Chances.resetDailyIfNeeded()
            if !isPro || mode == .adLoading { ads.loadRewardedAd() }
        }
        .onChange(of: mode) { _, mode in
            // 専属弁護人が1日の上限に達した、または解約したとき
            if mode == .adLoading { ads.loadRewardedAd() }
        }
    }

    private func tap() {
        guard validate() else { return }
        guard consented else {
            showConsent = true
            return
        }
        start()
    }

    private func start() {
        switch mode {
        case .pro, .free, .extra:
            run(true)
        case .watchAd:
            guard let root = UIApplication.rootViewController else {
                onError("error_ad_unavailable")
                return
            }
            ads.showAd(
                from: root,
                // 報酬は必ず回数として付与する。判定が失敗しても残り、広告なしで再試行できる
                onReward: { extra += 1 },
                onDismiss: { earned in if earned { run(true) } },
                onFailure: { onError("error_ad_unavailable") }
            )
        case .noAd:
            run(false)
        case .adFailed:
            ads.retryLoad()
        case .adLoading:
            break
        }
    }

    private func watchAdForExtraChance() {
        guard let root = UIApplication.rootViewController else { return }
        ads.showAd(from: root, onReward: { extra += 1 }, onFailure: { onError("error_ad_unavailable") })
    }
}

// MARK: - 年齢とAIへの送信の同意

struct ConsentView: View {
    /// 2.0 の同意（aiConsentGiven）とは送る内容も年齢条件も違うので、取り直す
    static let key = "aiConsentV3"

    let onAgree: () -> Void
    @AppStorage(ConsentView.key) private var consented = false
    @State private var isAdult = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("consent3_title")
                    .font(Theme.rounded(24, .heavy))
                    .foregroundColor(Theme.ink)

                VStack(alignment: .leading, spacing: 14) {
                    row("text.bubble", "consent3_send_chat")
                    row("photo", "consent3_send_photo")
                    row("eye.slash", "consent3_mask")
                    row("iphone", "consent3_local")
                }
                .card()

                Toggle(isOn: $isAdult) {
                    Text("consent3_adult")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Theme.ink)
                }
                .tint(Theme.pink)
                .card()
                .accessibilityIdentifier("consent_adult")

                Link(destination: Links.privacy) { Text("settings_privacy").underline() }
                    .font(.system(size: 14))
                    .foregroundColor(Theme.pinkText)

                Button {
                    consented = true
                    onAgree()
                    dismiss()
                } label: {
                    PrimaryButtonLabel(title: localized("consent_agree"), enabled: isAdult)
                }
                .disabled(!isAdult)
                .accessibilityIdentifier("consent_agree")

                Button(LocalizedStringKey("consent_cancel")) { dismiss() }
                    .foregroundColor(Theme.sub)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .padding(22)
        }
        .background(AppBackground())
    }

    private func row(_ icon: String, _ key: LocalizedStringKey) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon).foregroundColor(Theme.pink).frame(width: 24)
            Text(key).font(.system(size: 15)).foregroundColor(Theme.ink).lineSpacing(3)
        }
    }
}

enum Links {
    static let store = URL(string: "https://apps.apple.com/app/id6744615409")!
    static let review = URL(string: "https://apps.apple.com/app/id6744615409?action=write-review")!
    /// どこから来たかを、App Store Connect で合計だけ見るためのリンク
    static func campaign(_ name: String) -> URL {
        URL(string: "https://apps.apple.com/app/apple-store/id6744615409?pt=127727878&ct=\(name)&mt=8")!
    }
    static let privacy = URL(string: "https://changch223.github.io/love-signal-ai/privacy.html")!
    static let support = URL(string: "https://changch223.github.io/love-signal-ai/support.html")!
    static let terms = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!
}
