//
//  CasesView.swift
//  myakuari
//
//  事件簿: 相手ごとの記録と、脈の移り変わり
//

import SwiftData
import SwiftUI
import WidgetKit

struct CaseRow: View {
    let file: CaseFile

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(file.name).font(Theme.rounded(16)).foregroundColor(Theme.ink)
                Text("\(localized("case_hearings", file.hearings.count)) ・ \(file.updatedAt.formatted(date: .abbreviated, time: .omitted))")
                    .font(.system(size: 12)).foregroundColor(Theme.sub)
            }
            Spacer()
            if let score = file.latest?.score {
                Text("\(score)%").font(Theme.rounded(22, .heavy)).foregroundColor(Theme.pink)
            } else if let verdict = file.latest?.verdict {
                Text(LocalizedStringKey(verdict.titleKey)).font(.system(size: 12, weight: .bold))
                    .foregroundColor(Theme.sub).multilineTextAlignment(.trailing).frame(maxWidth: 110)
            }
            Image(systemName: "chevron.right").font(.system(size: 12, weight: .bold)).foregroundColor(Theme.sub)
        }
        .card()
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

struct CasesView: View {
    @Query(sort: \CaseFile.updatedAt, order: .reverse) private var files: [CaseFile]

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 10) {
                ForEach(files) { file in
                    NavigationLink { CaseView(file: file) } label: { CaseRow(file: file) }
                }
                PrivacyLine(key: "cases_privacy").padding(.top, 8)
            }
            .padding(20)
        }
        .background(AppBackground())
        .navigationTitle("cases_title")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct CaseView: View {
    let file: CaseFile
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var confirmDelete = false
    @State private var isDeleted = false

    var body: some View {
        ScrollView {
            if !isDeleted {
                VStack(spacing: 12) {
                    if file.scores.count >= 2 {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("case_trend").font(.system(size: 13, weight: .bold)).foregroundColor(Theme.pinkText)
                            ScoreTrend(scores: file.scores).frame(height: 130)
                        }
                        .card()
                    }
                    ForEach(Array(file.sortedHearings.enumerated().reversed()), id: \.element.id) { i, hearing in
                        NavigationLink { HearingView(hearing: hearing, plays: false) } label: {
                            row(hearing, number: i + 1)
                        }
                    }
                    if file.latest?.verdict?.outcome.allowsRetrial ?? true {
                        NavigationLink { EvidenceView(caseFile: file) } label: {
                            PrimaryButtonLabel(title: localized("court_retrial"), subtitle: localized("court_retrial_sub"))
                        }
                    }
                    Button("case_delete", role: .destructive) { confirmDelete = true }
                        .font(.system(size: 14, weight: .semibold))
                        .frame(minHeight: 44)
                }
                .padding(20)
            }
        }
        .background(AppBackground())
        .navigationTitle(isDeleted ? "" : file.name)
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog("case_delete_confirm", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("case_delete", role: .destructive) { delete() }
        }
    }

    private func row(_ hearing: Hearing, number: Int) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(localized("case_round", number)).font(Theme.rounded(15)).foregroundColor(Theme.ink)
                Text(hearing.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.system(size: 12)).foregroundColor(Theme.sub)
            }
            Spacer()
            if let score = hearing.score {
                Text("\(score)%").font(Theme.rounded(22, .heavy)).foregroundColor(Theme.pink)
            } else if let verdict = hearing.verdict {
                Text(LocalizedStringKey(verdict.titleKey)).font(.system(size: 13, weight: .bold)).foregroundColor(Theme.sub)
            }
        }
        .card()
        .accessibilityElement(children: .combine)
    }

    private func delete() {
        CaseStore.delete(file, in: context)
        isDeleted = true
        dismiss()
    }
}

@MainActor
enum CaseStore {
    /// ウィジェットには、いちばん新しい点数と日付だけを渡す（相手の呼び名は渡さない）
    static func syncWidget(in context: ModelContext) {
        let files = (try? context.fetch(FetchDescriptor<CaseFile>())) ?? []
        let latest = files.flatMap(\.hearings).filter { $0.score != nil }.max { $0.date < $1.date }
        let shared = UserDefaults(suiteName: "group.CHIA.myakuari")
        shared?.set(latest?.score, forKey: "latestScore")
        shared?.set(latest?.date, forKey: "latestDate")
        WidgetCenter.shared.reloadAllTimelines()
    }

    /// 陪審ページが開いていれば、サーバー側も消す（失敗しても7日で消える）
    static func delete(_ file: CaseFile, in context: ModelContext) {
        JuryCleanup.add(file.hearings.compactMap(\.jury))
        context.delete(file)
        try? context.save()
        syncWidget(in: context)
        Task { await JuryCleanup.run() }
    }
}

/// 取り下げ待ちの投票ページ。通信できなくても鍵を失わず、次に開いたときにやり直す
@MainActor
enum JuryCleanup {
    private static let key = "juryCleanup"

    static var pending: [JuryTicket] {
        get { UserDefaults.standard.data(forKey: key).flatMap { try? JSONDecoder().decode([JuryTicket].self, from: $0) } ?? [] }
        set { UserDefaults.standard.set(try? JSONEncoder().encode(newValue), forKey: key) }
    }

    static func add(_ tickets: [JuryTicket]) {
        pending += tickets.filter { $0.isOpen && !pending.contains($0) }
    }

    static func run() async {
        for ticket in pending {
            if ticket.isOpen {
                do { try await CourtAPI.closeJury(ticket) }
                catch CourtAPI.Failure.notFound {}
                catch { continue }
            }
            pending.removeAll { $0 == ticket }
        }
    }
}

struct ScoreTrend: View {
    let scores: [Int]

    private static func points(_ values: [Int], in size: CGSize) -> [CGPoint] {
        let step: CGFloat = (size.width - 36) / CGFloat(max(values.count - 1, 1))
        return values.enumerated().map { i, score in
            let ratio = 1 - CGFloat(score) / 100
            return CGPoint(x: 18 + step * CGFloat(i), y: 22 + (size.height - 34) * ratio)
        }
    }

    var body: some View {
        GeometryReader { geo in
            let values = Array(scores.suffix(10))
            let points = Self.points(values, in: geo.size)
            Path { p in p.addLines(points) }
                .stroke(Theme.pink, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
            ForEach(points.indices, id: \.self) { i in
                Circle().fill(Theme.pink).frame(width: 9, height: 9).position(points[i])
                Text("\(values[i])").font(Theme.rounded(12)).foregroundColor(Theme.ink)
                    .position(x: points[i].x, y: points[i].y - 14)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(scores.map { "\($0)%" }.joined(separator: ", ")))
    }
}
