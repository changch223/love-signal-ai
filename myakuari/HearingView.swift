//
//  HearingView.swift
//  myakuari
//
//  審理の演出と判決文
//

import StoreKit
import SwiftUI

struct HearingView: View {
    let lines: [ChatLine]
    let verdict: Verdict
    let hearing: Hearing?   // 見本の裁判では nil

    @State private var shown: Int
    @State private var showsVerdict: Bool
    @State private var score = 0
    @State private var shareImage: Image?
    @State private var copied = false
    @AppStorage("completedHearings") private var completedHearings = 0
    @AppStorage("reviewAskedVersion") private var reviewAskedVersion = ""
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.requestReview) private var requestReview

    private let plays: Bool

    init(hearing: Hearing, plays: Bool) {
        self.init(lines: hearing.lines, verdict: hearing.verdict ?? .unreadable, hearing: hearing, plays: plays)
    }

    init(lines: [ChatLine], verdict: Verdict, hearing: Hearing? = nil, plays: Bool) {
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
        }
        .background(AppBackground())
        .safeAreaInset(edge: .bottom) { if showsVerdict { AdBanner() } else { playBar } }
        .navigationTitle(hearing?.caseFile?.name ?? localized("sample_title"))
        .navigationBarTitleDisplayMode(.inline)
        .task { await play() }
    }

    // MARK: 進行

    private func play() async {
        renderShareImage()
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
        askForReviewIfNeeded()
    }

    /// 2回目以降の判決を読み終えたころに、バージョンごとに1回だけ。点数では出し分けない
    private func askForReviewIfNeeded() {
        guard hearing != nil else { return }
        completedHearings += 1
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
        guard completedHearings >= 2, reviewAskedVersion != version, !AdGate.isScreenshot,
              verdict.score != nil else { return }
        Task {
            try? await Task.sleep(for: .seconds(12))
            reviewAskedVersion = version
            requestReview()
        }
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
            if hearing.jury != nil || (verdict.jury_token != nil && hearing.date > Date().addingTimeInterval(-7 * 86400)) { JurySection(hearing: hearing, verdict: verdict) }
            if let shareImage, let final = verdict.score {
                ShareLink(item: shareImage,
                          preview: SharePreview(localized("share_title", final), image: shareImage)) {
                    SecondaryButtonLabel(title: localized("verdict_share"), systemImage: "square.and.arrow.up")
                }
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

    @MainActor
    private func renderShareImage() {
        guard shareImage == nil, hearing != nil, let final = verdict.score, let summary = verdict.summary else { return }
        let renderer = ImageRenderer(content: VerdictShareCard(title: localized(verdict.titleKey), score: final,
                                                               summary: summary, qr: QRCode.image(for: Links.store)))
        renderer.scale = 3
        shareImage = renderer.uiImage.map(Image.init(uiImage:))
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

    @State private var ticket: JuryTicket?
    @State private var votes: JuryVotes?
    @State private var available = false
    @State private var working = false
    @State private var showConfirm = false
    @State private var errorKey: String?
    @Environment(\.modelContext) private var context

    var body: some View {
        Group {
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
            votes = try await CourtAPI.votes(ticket)
            errorKey = nil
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

// MARK: - 共有カード（AIの要約だけ。原文、名前、写真は載せない）

struct VerdictShareCard: View {
    let title: String
    let score: Int
    let summary: Verdict.Summary
    let qr: UIImage?

    var body: some View {
        VStack(spacing: 12) {
            Text("share_heading").font(Theme.rounded(15)).foregroundColor(Theme.sub)
            Text(title).font(Theme.rounded(20, .heavy)).foregroundColor(Theme.ink).multilineTextAlignment(.center)
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text("\(score)").font(Theme.rounded(80, .heavy))
                Text("%").font(Theme.rounded(30, .heavy))
            }
            .foregroundColor(Theme.pink)
            side("side_defense", summary.defense, Theme.pinkText)
            side("side_prosecution", summary.prosecution, Theme.navy)
            Spacer(minLength: 0)
            HStack(spacing: 12) {
                if let qr {
                    Image(uiImage: qr).interpolation(.none).resizable().frame(width: 64, height: 64)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("title_text").font(Theme.rounded(16)).foregroundColor(Theme.ink)
                    Text("share_qr").font(.system(size: 12)).foregroundColor(Theme.sub)
                }
                Spacer()
            }
            .padding(10)
            .background(RoundedRectangle(cornerRadius: 14).fill(.white))
        }
        .padding(24)
        .frame(width: 360, height: 560)
        .background(LinearGradient(colors: [Theme.bgTop, Theme.bgBottom], startPoint: .top, endPoint: .bottom))
    }

    private func side(_ label: LocalizedStringKey, _ text: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label).font(.system(size: 12, weight: .bold)).foregroundColor(color)
            Text(text).font(.system(size: 14)).foregroundColor(Theme.ink).lineLimit(4)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 14).fill(.white))
    }
}

enum QRCode {
    static func image(for url: URL) -> UIImage? {
        guard let filter = CIFilter(name: "CIQRCodeGenerator") else { return nil }
        filter.setValue(Data(url.absoluteString.utf8), forKey: "inputMessage")
        filter.setValue("M", forKey: "inputCorrectionLevel")
        guard let out = filter.outputImage?.transformed(by: CGAffineTransform(scaleX: 8, y: 8)),
              let cg = CIContext().createCGImage(out, from: out.extent) else { return nil }
        return UIImage(cgImage: cg)
    }
}
