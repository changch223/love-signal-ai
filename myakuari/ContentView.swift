import SwiftData
import SwiftUI

struct ContentView: View {
    @AppStorage(Chances.freeKey)   private var free = 1
    @AppStorage(Chances.extraKey)  private var extra = 0
    @AppStorage(Chances.ticketKey) private var tickets = 0
    @AppStorage(Chances.proKey)    private var isPro = false
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \CaseFile.updatedAt, order: .reverse) private var files: [CaseFile]

    // 今できることを最初に伝える（無料か、残り何回か、広告が要るか）
    private var chipText: String {
        if isPro { return localized("home_chip_pro") }
        if free > 0 { return localized("home_chip_free", free) }
        if extra + tickets > 0 { return localized("home_chip_extra", extra + tickets) }
        return localized("home_chip_ad")
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    header
                    VStack(spacing: 12) {
                        ChipView(text: chipText)
                        NavigationLink { EvidenceView() } label: {
                            PrimaryButtonLabel(title: localized("home_cta_court"), subtitle: localized("home_cta_court_sub"))
                        }
                        .simultaneousGesture(TapGesture().onEnded { ButtonSoundPlayer.playSound() })
                        .accessibilityIdentifier("open_court")
                        if files.isEmpty {
                            NavigationLink { HearingView(lines: Sample.lines, verdict: Sample.verdict, plays: true) } label: {
                                SecondaryButtonLabel(title: localized("home_sample"), systemImage: "play.fill")
                            }
                            .accessibilityIdentifier("open_sample")
                        }
                        PrivacyLine(key: "home_privacy")
                    }
                    if CourtDatabase.isTemporary {
                        Text("home_db_error").font(.system(size: 14)).foregroundColor(Theme.warnInk).card()
                    }
                    if !files.isEmpty { cases }
                    NavigationLink { AnalysisView() } label: {
                        Label("home_photo", systemImage: "photo.on.rectangle")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(Theme.pinkText)
                            .frame(minHeight: 44)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
            }
            .background(AppBackground())
            .safeAreaInset(edge: .bottom) { AdBanner() }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink { SettingsView() } label: { Image(systemName: "gearshape") }
                        .accessibilityLabel(Text("settings_title"))
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
        }
        .tint(Theme.pinkText)
        .onAppear { Chances.resetDailyIfNeeded() }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            Chances.resetDailyIfNeeded()
            Task { await Store.shared.refreshEntitlement() }
            Task { await JuryCleanup.run() }
        }
    }

    private var header: some View {
        VStack(spacing: 12) {
            Image("logo").resizable().scaledToFit()
                .frame(width: files.isEmpty ? 96 : 60, height: files.isEmpty ? 96 : 60)
                .accessibilityHidden(true)
            Text("home_headline")
                .font(Theme.rounded(30, .heavy)).foregroundColor(Theme.ink)
            PulseView(beats: 1).frame(height: 32).padding(.horizontal, 48)
            if files.isEmpty {
                Text("home_lead").font(.system(size: 16)).foregroundColor(Theme.sub).lineSpacing(4)
            }
        }
        .multilineTextAlignment(.center)
    }

    private var cases: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("cases_title").font(Theme.rounded(18)).foregroundColor(Theme.ink)
                Spacer()
                if files.count > 3 {
                    NavigationLink("cases_all") { CasesView() }.font(.system(size: 14, weight: .semibold))
                }
            }
            ForEach(files.prefix(3)) { file in
                NavigationLink { CaseView(file: file) } label: { CaseRow(file: file) }
            }
        }
    }
}
