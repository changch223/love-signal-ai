//
//  HearingView.swift
//  myakuari
//
//  審理の演出と判決文
//

import StoreKit
import SwiftUI
import UIKit

struct HearingView: View {
    let lines: [ChatLine]
    let verdict: Verdict
    let hearing: Hearing?   // 見本の裁判では nil

    @State private var shown: Int
    @State private var showsVerdict: Bool
    @State private var score = 0
    @State private var showShare = false
    @State private var reviewDue = false
    @State private var copied = false
    @AppStorage("completedHearings") private var completedHearings = 0
    @AppStorage("reviewAskedVersion") private var reviewAskedVersion = ""
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.requestReview) private var requestReview

    private let plays: Bool
    private let showsJury: Bool

    /// showsJury: 届いた票を見に来たとき。陪審の欄まで送る
    init(hearing: Hearing, plays: Bool, showsJury: Bool = false) {
        self.init(lines: hearing.lines, verdict: hearing.verdict ?? .unreadable, hearing: hearing, plays: plays,
                  showsJury: showsJury)
    }

    init(lines: [ChatLine], verdict: Verdict, hearing: Hearing? = nil, plays: Bool, showsJury: Bool = false) {
        self.showsJury = showsJury
        self.lines = lines
        self.verdict = verdict
        self.hearing = hearing
        // 主張がない判決（危険の兆候など）は、演出せずにすぐ伝える
        self.plays = plays && !verdict.debate.isEmpty
        _shown = State(initialValue: self.plays ? 0 : verdict.debate.count)
        _showsVerdict = State(initialValue: !self.plays)
        _score = State(initialValue: self.plays ? 0 : verdict.score ?? 0)
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 14) {
                    if hearing == nil {
                        ChipView(text: localized("sample_chip"))
                    }
                    if showsVerdict { verdictCard.id("verdict") }
                    if !verdict.debate.isEmpty { debate }
                    if showsVerdict { afterVerdict }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
            }
            .onChange(of: shown) { _, n in
                guard !showsVerdict else { return }
                withAnimation { proxy.scrollTo("statement\(n - 1)", anchor: .center) }
            }
            .onChange(of: showsVerdict) { _, on in
                if on { proxy.scrollTo("verdict", anchor: .top) }
            }
            .task {
                guard showsJury else { return }
                try? await Task.sleep(for: .seconds(0.4))
                withAnimation(reduceMotion ? nil : .default) { proxy.scrollTo("jury", anchor: .center) }
            }
        }
        .background(AppBackground())
        .safeAreaInset(edge: .bottom) { if showsVerdict { AdBanner() } else { playBar } }
        .navigationTitle(hearing?.caseFile?.name ?? localized("sample_title"))
        .navigationBarTitleDisplayMode(.inline)
        .task { await play() }
        .task(id: reviewDue) { await askForReview() }
        .sheet(isPresented: $showShare) { VerdictShareSheet(verdict: verdict) }
    }

    // MARK: 進行

    private func play() async {
        guard !showsVerdict, shown == 0 else { return }
        while shown < verdict.debate.count {
            try? await Task.sleep(for: .seconds(shown == 0 ? 0.6 : 2.6))
            if Task.isCancelled || showsVerdict { return }
            withAnimation(reduceMotion ? nil : .spring(duration: 0.45)) { shown += 1 }
        }
    }

    private func reveal() {
        shown = verdict.debate.count
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.3)) { showsVerdict = true }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        if reduceMotion { score = verdict.score ?? 0 } else {
            withAnimation(.easeOut(duration: 1.0)) { score = verdict.score ?? 0 }
        }
        if hearing != nil {
            completedHearings += 1
            reviewDue = true
        }
    }

    /// 判決を読み終えたころか、友だちの票を見たころに頼む。バージョンごとに1回だけで、点数や票の中身では出し分けない。
    /// 画面を離れると .task ごと取り消される。共有や確認の画面が出ている間は、閉じてから数え直す
    private func askForReview() async {
        guard reviewDue, verdict.score != nil, !AdGate.isScreenshot,
              ReviewPrompt.isDue(completed: completedHearings, askedVersion: reviewAskedVersion) else { return }
        var calm = 0
        while calm < ReviewPrompt.calmSeconds {
            try? await Task.sleep(for: .seconds(1))
            if Task.isCancelled { return }
            calm = ReviewPrompt.isScreenClear ? calm + 1 : 0
        }
        guard ReviewPrompt.isDue(completed: completedHearings, askedVersion: reviewAskedVersion) else { return }
        reviewAskedVersion = ReviewPrompt.version
        requestReview()
    }

    private var playBar: some View {
        Button { reveal() } label: {
            PrimaryButtonLabel(title: localized(shown < verdict.debate.count ? "court_skip" : "court_hear_verdict"))
        }
        .accessibilityIdentifier("reveal")
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(Theme.bgBottom.ignoresSafeArea(edges: .bottom))
    }

    // MARK: 審理

    private var debate: some View {
        VStack(spacing: 12) {
            ForEach(Array(verdict.debate.prefix(shown).enumerated()), id: \.offset) { i, item in
                StatementCard(side: item.side, statement: item.statement, lines: lines)
                    .id("statement\(i)")
                    .transition(.move(edge: item.side == .defense ? .leading : .trailing).combined(with: .opacity))
            }
        }
    }

    // MARK: 判決

    private var verdictCard: some View {
        VStack(spacing: 10) {
            Text(LocalizedStringKey(verdict.titleKey))
                .font(Theme.rounded(22, .heavy))
                .foregroundColor(Theme.ink)
                .multilineTextAlignment(.center)
            if let final = verdict.score {
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text("\(score)")
                        .font(Theme.rounded(84, .heavy))
                        .contentTransition(.numericText(value: Double(score)))
                    Text("%").font(Theme.rounded(32, .heavy))
                }
                .foregroundColor(Theme.pink)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(localized("share_title", final)))
                Text("score_label").font(.system(size: 13, weight: .semibold)).foregroundColor(Theme.sub)
            }
            Text(verdict.ruling)
                .font(.system(size: 16))
                .foregroundColor(Theme.ink)
                .lineSpacing(4)
                .frame(maxWidth: .infinity, alignment: .leading)
                .textSelection(.enabled)
            if verdict.outcome == .danger {
                Text("safety_help")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Theme.warnInk)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Theme.warnBg))
            }
        }
        .card()
    }

    @ViewBuilder
    private var afterVerdict: some View {
        if !verdict.evidence.isEmpty { evidence }

        if !verdict.next_step.isEmpty || !verdict.reply.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text("result_next").font(.system(size: 13, weight: .bold)).foregroundColor(Theme.pinkText)
                if !verdict.next_step.isEmpty {
                    Text(verdict.next_step).font(.system(size: 16)).foregroundColor(Theme.ink).lineSpacing(4)
                }
                if !verdict.reply.isEmpty {
                    HStack(alignment: .top) {
                        Text(verdict.reply).font(.system(size: 16)).foregroundColor(Theme.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Button {
                            UIPasteboard.general.string = verdict.reply
                            copied = true
                        } label: {
                            Label(copied ? "copied" : "copy", systemImage: copied ? "checkmark" : "doc.on.doc")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(Theme.pinkText)
                                .frame(minHeight: 34)
                        }
                    }
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 14).fill(Theme.pinkSoft.opacity(0.6)))
                }
            }
            .card()
        }

        if let hearing {
            // 公開用の要約の署名は7日で切れる
            if hearing.jury != nil || (verdict.jury_token != nil && hearing.date > Date().addingTimeInterval(-7 * 86400)) {
                JurySection(hearing: hearing, verdict: verdict) { reviewDue = true }.id("jury")
            }
            if verdict.score != nil {
                Button { showShare = true } label: {
                    SecondaryButtonLabel(title: localized("verdict_share"), systemImage: "square.and.arrow.up")
                }
                .accessibilityIdentifier("share_verdict")
            }
            // 引くべきときに、すぐ次の審理をすすめない（新しい連絡が来たら事件簿から再審できる）
            if verdict.outcome.allowsRetrial, verdict.outcome != .stepBack, let file = hearing.caseFile {
                NavigationLink { EvidenceView(caseFile: file) } label: {
                    PrimaryButtonLabel(title: localized("court_retrial"), subtitle: localized("court_retrial_sub"))
                }
            }
        } else {
            NavigationLink { EvidenceView() } label: {
                PrimaryButtonLabel(title: localized("home_cta_court"))
            }
        }

        Text("disclaimer_text")
            .font(.footnote).foregroundColor(Theme.sub).multilineTextAlignment(.center)
    }

    private var evidence: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("verdict_evidence").font(.system(size: 13, weight: .bold)).foregroundColor(Theme.pinkText)
            ForEach(Array(verdict.evidence.sorted { $0.weight > $1.weight }.prefix(3).enumerated()), id: \.offset) { _, e in
                VStack(alignment: .leading, spacing: 6) {
                    QuoteBubble(line: lines.cited(e.message_id))
                    HStack(alignment: .top, spacing: 8) {
                        Text(e.side == .defense ? "side_plus" : "side_minus")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(e.side == .defense ? Theme.pinkText : Theme.navy)
                            .padding(.horizontal, 8).padding(.vertical, 3)
                            .background(Capsule().fill(e.side == .defense ? Theme.pinkSoft : Theme.navySoft))
                        Text(e.reading).font(.system(size: 14)).foregroundColor(Theme.ink)
                    }
                }
            }
        }
        .card()
    }
}

enum ReviewPrompt {
    static let calmSeconds = 12

    static var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
    }

    /// はじめての審理では頼まない
    static func isDue(completed: Int, askedVersion: String, version: String = version) -> Bool {
        completed >= 2 && askedVersion != version
    }

    /// 共有シート、確認画面、広告などが重なっていない
    @MainActor static var isScreenClear: Bool {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }
        guard let window = scene?.keyWindow, let root = window.rootViewController else { return false }
        return root.presentedViewController == nil
    }
}

extension Verdict {
    /// 保存した判決を読めなかったとき
    static var unreadable: Verdict {
        Verdict(outcome: .insufficient, score: nil, evidence: [], defense: [], prosecution: [],
                ruling: localized("error_service_unavailable"), next_step: "", reply: "", summary: nil, jury_token: nil)
    }
}

extension Array where Element == ChatLine {
    /// 発言番号は1から
    func cited(_ id: Int) -> ChatLine? { indices.contains(id - 1) ? self[id - 1] : nil }
}

// MARK: - 部品

struct QuoteBubble: View {
    let line: ChatLine?

    var body: some View {
        if let line {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(line.who == .me ? "who_me" : "who_them")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(Theme.sub)
                Text(line.text)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Theme.ink)
                    .lineLimit(4)
            }
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background(RoundedRectangle(cornerRadius: 14)
                .fill(line.who == .me ? Theme.pinkSoft.opacity(0.6) : Theme.navySoft))
        }
    }
}

struct StatementCard: View {
    let side: Verdict.Evidence.Side
    let statement: Verdict.Statement
    let lines: [ChatLine]

    private var color: Color { side == .defense ? Theme.pinkText : Theme.navy }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(side == .defense ? "side_defense" : "side_prosecution",
                  systemImage: side == .defense ? "heart.fill" : "magnifyingglass")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(color)
            Text(statement.text)
                .font(Theme.rounded(17, .semibold))
                .foregroundColor(Theme.ink)
                .lineSpacing(3)
            ForEach(statement.cites, id: \.self) { QuoteBubble(line: lines.cited($0)) }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 18).fill(.white))
        .overlay(RoundedRectangle(cornerRadius: 18)
            .strokeBorder(side == .defense ? Theme.pink.opacity(0.5) : Theme.navy.opacity(0.35), lineWidth: 1.5))
        .padding(side == .defense ? .trailing : .leading, 20)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - 友だちの陪審

struct JurySection: View {
    let hearing: Hearing
    let verdict: Verdict
    var onVotesSeen: () -> Void = {}

    @State private var ticket: JuryTicket?
    @State private var votes: JuryVotes?
    @State private var available = false
    @State private var working = false
    @State private var showConfirm = false
    @State private var errorKey: String?
    @Environment(\.modelContext) private var context

    var body: some View {
        // 中身が空の Group には .task が付かず、欄がずっと出ない。空でも残る VStack に付ける
        VStack(spacing: 0) {
            if available || ticket != nil {
                VStack(alignment: .leading, spacing: 10) {
                    Text("jury_title").font(Theme.rounded(18)).foregroundColor(Theme.ink)
                    if let ticket { open(ticket) } else { invite }
                    if let errorKey {
                        Text(LocalizedStringKey(errorKey)).font(.system(size: 13)).foregroundColor(Theme.warnInk)
                    }
                }
                .card()
            }
        }
        .task {
            ticket = hearing.jury
            if let ticket {
                await refresh(ticket)
            } else {
                available = await CourtAPI.juryIsAvailable()
            }
        }
        .sheet(isPresented: $showConfirm) { confirm }
    }

    private var invite: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("jury_sub").font(.system(size: 14)).foregroundColor(Theme.sub)
            Button { showConfirm = true } label: {
                SecondaryButtonLabel(title: localized("jury_open"), systemImage: "person.3.fill")
            }
            .accessibilityIdentifier("jury_open")
            .disabled(working)
        }
    }

    @ViewBuilder
    private func open(_ ticket: JuryTicket) -> some View {
        if let votes {
            HStack {
                tally("verdict_yes", votes.yes)
                tally("verdict_maybe", votes.maybe)
                tally("verdict_no", votes.no)
            }
        }
        if ticket.isOpen {
            ShareLink(item: ticket.url, message: Text("jury_message")) {
                SecondaryButtonLabel(title: localized("jury_invite"), systemImage: "square.and.arrow.up")
            }
            HStack {
                Button("jury_refresh") { Task { await refresh(ticket) } }
                Spacer()
                Button("jury_close", role: .destructive) { close(ticket) }
            }
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(Theme.pinkText)
            .frame(minHeight: 36)
            .disabled(working)
        } else {
            Text("jury_ended").font(.system(size: 13)).foregroundColor(Theme.sub)
        }
    }

    private func tally(_ key: LocalizedStringKey, _ n: Int) -> some View {
        VStack {
            Text("\(n)").font(Theme.rounded(28, .heavy)).foregroundColor(Theme.pink)
            Text(key).font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.sub)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    /// 公開する文面を、出す前に本人が確かめる
    private var confirm: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("jury_confirm_title").font(Theme.rounded(22, .heavy)).foregroundColor(Theme.ink)
                Text("jury_confirm_sub").font(.system(size: 15)).foregroundColor(Theme.sub)
                if let s = verdict.summary {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(s.case)
                        Text("side_defense").font(.caption.bold()).foregroundColor(Theme.pinkText)
                        Text(s.defense)
                        Text("side_prosecution").font(.caption.bold()).foregroundColor(Theme.navy)
                        Text(s.prosecution)
                        if let score = verdict.score { Text(localized("share_title", score)).bold() }
                    }
                    .font(.system(size: 15)).foregroundColor(Theme.ink)
                    .card()
                }
                Button {
                    showConfirm = false
                    start()
                } label: { PrimaryButtonLabel(title: localized("jury_publish")) }
                    .accessibilityIdentifier("jury_publish")
                Button("consent_cancel") { showConfirm = false }
                    .foregroundColor(Theme.sub).frame(maxWidth: .infinity, minHeight: 44)
            }
            .padding(22)
        }
        .background(AppBackground())
    }

    private func start() {
        guard let token = verdict.jury_token, !working else { return }
        working = true
        errorKey = nil
        Task {
            do {
                let new = try await CourtAPI.openJury(token: token)
                // 待っている間に事件が削除されていたら、公開したページも取り下げる
                guard hearing.modelContext != nil, !hearing.isDeleted else {
                    JuryCleanup.add([new])
                    await JuryCleanup.run()
                    return
                }
                hearing.jury = new
                try? context.save()
                ticket = new
                votes = JuryVotes(yes: 0, maybe: 0, no: 0)
            } catch {
                errorKey = "jury_error"
            }
            working = false
        }
    }

    private func refresh(_ ticket: JuryTicket) async {
        guard ticket.isOpen else { return }
        do {
            let new = try await CourtAPI.votes(ticket)
            votes = new
            errorKey = nil
            JuryNews.shared.markSeen(ticket.id, total: new.total)
            if new.total > 0 { onVotesSeen() }
        } catch {
            errorKey = "jury_error"
        }
    }

    private func close(_ old: JuryTicket) {
        working = true
        Task {
            do {
                try await CourtAPI.closeJury(old)
                guard hearing.modelContext != nil, !hearing.isDeleted else { return }
                hearing.jury = nil
                try? context.save()
                ticket = nil
                votes = nil
                available = true
            } catch {
                errorKey = "jury_error"
            }
            working = false
        }
    }
}
