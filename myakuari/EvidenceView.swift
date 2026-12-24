//
//  EvidenceView.swift
//  myakuari
//
//  証拠の提出: スクショか貼り付けからトークを読み取り、発言者を確かめる
//

import PhotosUI
import SwiftData
import SwiftUI

struct EvidenceView: View {
    /// 再審なら、その事件
    var caseFile: CaseFile?

    @Environment(\.modelContext) private var context
    @AppStorage("hasCompletedAnalysis") private var hasCompletedAnalysis = false

    @State private var lines: [ChatLine]
    @State private var name: String
    @State private var hiddenNames: String
    @State private var note = ""
    @State private var picked: [PhotosPickerItem] = []
    @State private var isReading = false
    @State private var isHolding = false
    @State private var showPaste = false
    @State private var pasted = ""
    @State private var errorKey: String?
    @State private var finished: Hearing?
    @State private var task: Task<Void, Never>?
    @FocusState private var focused: Bool

    init(caseFile: CaseFile? = nil, lines: [ChatLine]? = nil) {
        self.caseFile = caseFile
        _lines = State(initialValue: lines ?? caseFile?.latest?.lines ?? [])
        // 「名前のない事件」は呼び名として扱わない
        let saved = caseFile?.name ?? ""
        _name = State(initialValue: saved == localized("case_unnamed") ? "" : saved)
        _hiddenNames = State(initialValue: caseFile?.hiddenNames ?? "")
    }

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView {
                VStack(spacing: 16) {
                    VStack(spacing: 6) {
                        Text(caseFile == nil ? "evidence_title" : "evidence_title_retrial")
                            .font(Theme.rounded(24, .heavy))
                            .foregroundColor(Theme.ink)
                        Text(caseFile == nil ? "evidence_sub" : "evidence_sub_retrial")
                            .font(.system(size: 14))
                            .foregroundColor(Theme.sub)
                    }
                    .multilineTextAlignment(.center)

                    if let errorKey { errorCard(errorKey) }

                    sources
                    if !lines.isEmpty { transcript }
                    details
                    Text("disclaimer_text")
                        .font(.footnote)
                        .foregroundColor(Theme.sub)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
            }
            .scrollDismissesKeyboard(.interactively)

            if isHolding { holding }
        }
        .safeAreaInset(edge: .bottom) {
            if !isHolding && !focused {
                HearingGate(titleKey: caseFile == nil ? "court_open" : "court_retrial",
                            validate: validate, run: hold, onError: { errorKey = $0 })
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(isHolding)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(LocalizedStringKey("keyboard_done")) { focused = false }
            }
        }
        .navigationDestination(item: $finished) { hearing in
            HearingView(hearing: hearing, plays: true)
        }
        .onChange(of: picked) { _, items in read(items) }
        .sheet(isPresented: $showPaste) { pasteSheet }
        .onDisappear { if finished == nil { task?.cancel() } }
    }

    // MARK: 取り込み

    private var sources: some View {
        VStack(spacing: 10) {
            PhotosPicker(selection: $picked, maxSelectionCount: 5, selectionBehavior: .ordered, matching: .images) {
                SecondaryButtonLabel(title: localized(isReading ? "evidence_reading" : "evidence_pick"),
                                     systemImage: "text.viewfinder")
            }
            .disabled(isReading)
            Button { showPaste = true } label: {
                Label("evidence_paste", systemImage: "doc.on.clipboard")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Theme.pinkText)
                    .frame(minHeight: 36)
            }
            .accessibilityIdentifier("paste_button")
            PrivacyLine(key: "evidence_privacy")
        }
        .card()
    }

    private func read(_ items: [PhotosPickerItem]) {
        guard !items.isEmpty else { return }
        isReading = true
        errorKey = nil
        Task {
            // 1枚ずつ足して、画像どうしの重なりも取り除く
            for item in items {
                if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                    let found = await Transcript.read(image)
                    lines = Transcript.merged(lines, adding: found)
                    if found.isEmpty { errorKey = "evidence_error_read" }
                } else {
                    errorKey = "evidence_error_read"
                }
            }
            picked = []
            isReading = false
        }
    }

    private func add(_ found: [ChatLine]) {
        if found.isEmpty {
            errorKey = "evidence_error_read"
            return
        }
        lines = Transcript.merged(lines, adding: found)
    }

    private var pasteSheet: some View {
        NavigationStack {
            TextEditor(text: $pasted)
                .scrollContentBackground(.hidden)
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 16).fill(.white))
                .overlay(alignment: .topLeading) {
                    if pasted.isEmpty {
                        Text("evidence_paste_hint")
                            .foregroundColor(Theme.sub)
                            .padding(20)
                            .allowsHitTesting(false)
                    }
                }
                .padding(16)
                .background(AppBackground())
                .navigationTitle("evidence_paste")
                .navigationBarTitleDisplayMode(.inline)
                .accessibilityIdentifier("paste_editor")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("consent_cancel") { showPaste = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("evidence_add") {
                            errorKey = nil
                            add(Transcript.parse(pasted))
                            pasted = ""
                            showPaste = false
                        }
                        .disabled(pasted.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
        }
        .tint(Theme.pinkText)
    }

    // MARK: 読み取った発言

    private var transcript: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("evidence_check")
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(Theme.ink)
            Text("evidence_check_sub")
                .font(.system(size: 13))
                .foregroundColor(Theme.sub)
            HStack {
                Button("evidence_swap") {
                    for i in lines.indices { lines[i].who = lines[i].who.other }
                }
                Spacer()
                Button("evidence_clear", role: .destructive) { lines = [] }
            }
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(Theme.pinkText)
            .frame(minHeight: 32)

            LazyVStack(spacing: 8) {
                ForEach($lines) { $line in
                    HStack(spacing: 8) {
                        if line.who == .me { Spacer(minLength: 24) }
                        Button { line.who = line.who.other } label: {
                            Text(line.who == .me ? "who_me" : "who_them")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(line.who == .me ? .white : Theme.navy)
                                .frame(minWidth: 44, minHeight: 34)
                                .background(Capsule().fill(line.who == .me ? Theme.pinkText : Theme.navySoft))
                        }
                        .accessibilityHint(Text("evidence_check_sub"))
                        TextField("", text: $line.text, axis: .vertical)
                            .focused($focused)
                            .font(.system(size: 15))
                            .foregroundColor(Theme.ink)
                            .padding(10)
                            .background(RoundedRectangle(cornerRadius: 14)
                                .fill(line.who == .me ? Theme.pinkSoft : Theme.navySoft))
                        Button { lines.removeAll { $0.id == line.id } } label: {
                            Image(systemName: "xmark").font(.system(size: 12, weight: .bold))
                                .foregroundColor(Theme.sub)
                                .frame(width: 30, height: 34)
                        }
                        .accessibilityLabel(Text("evidence_remove"))
                        if line.who == .them { Spacer(minLength: 12) }
                    }
                }
            }
        }
        .buttonStyle(.plain)
        .card()
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 12) {
            field("evidence_name", hint: "evidence_name_hint", text: $name, limit: 20)
            field("evidence_hide", hint: "evidence_hide_hint", text: $hiddenNames, limit: 100)
            field("input_note_label", hint: "input_note_placeholder", text: $note, limit: 300)
        }
        .card()
    }

    private func field(_ label: LocalizedStringKey, hint: LocalizedStringKey, text: Binding<String>, limit: Int) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.system(size: 13, weight: .bold)).foregroundColor(Theme.ink)
            TextField("", text: text, prompt: Text(hint).foregroundColor(Theme.sub), axis: .vertical)
                .focused($focused)
                .font(.system(size: 15))
                .foregroundColor(Theme.ink)
                .accessibilityLabel(Text(label))
                .onChange(of: text.wrappedValue) { _, v in
                    if v.count > limit { text.wrappedValue = String(v.prefix(limit)) }
                }
            Divider()
        }
    }

    private func errorCard(_ key: String) -> some View {
        Label(LocalizedStringKey(key), systemImage: "exclamationmark.triangle.fill")
            .font(.system(size: 14, weight: .medium))
            .foregroundColor(Theme.warnInk)
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 16).fill(Theme.warnBg))
            .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Theme.warnLine, lineWidth: 1))
    }

    // MARK: 審理

    private var holding: some View {
        ZStack {
            AppBackground()
            VStack(spacing: 20) {
                PulseView(beats: 3, animated: true).frame(height: 56).padding(.horizontal, 32)
                Text("court_loading")
                    .font(Theme.rounded(24, .heavy))
                    .foregroundColor(Theme.ink)
                Text("court_loading_sub")
                    .font(.system(size: 15))
                    .foregroundColor(Theme.sub)
                Button(LocalizedStringKey("consent_cancel")) { task?.cancel() }
                    .foregroundColor(Theme.pinkText)
                    .frame(minHeight: 44)
            }
            .multilineTextAlignment(.center)
            .padding(28)
        }
    }

    private func validate() -> Bool {
        focused = false
        // 読み取りの途中では始めない（証拠がそろわないまま回数を使わせない）
        guard !isReading else { return false }
        errorKey = nil
        if Transcript.fitted(lines).isEmpty {
            errorKey = "evidence_error_empty"
        } else if !lines.contains(where: { $0.who == .them }) {
            errorKey = "evidence_error_them"
        }
        return errorKey == nil
    }

    private func hold(consumesChance: Bool) {
        guard !isHolding else { return }
        isHolding = true
        errorKey = nil
        let sent = Transcript.fitted(lines)
        let label = name.trimmingCharacters(in: .whitespacesAndNewlines)
        // 呼び名も伏せる。漢字1文字などは本文を壊すので、伏せたい名前に書かれたときだけ
        let labels = [label].filter { $0.count > 1 || $0.first?.isASCII == true }
        let names = Transcript.names(from: hiddenNames) + labels
        let previous = caseFile?.latest?.score
        task = Task {
            defer { isHolding = false }
            do {
                let verdict = try await CourtAPI.hold(lines: sent, names: names, note: note, previousScore: previous)
                try Task.checkCancellation()
                if consumesChance { Chances.consume() }
                hasCompletedAnalysis = true
                finished = save(verdict, lines: sent, label: label)
            } catch let failure as CourtAPI.Failure {
                if !Task.isCancelled { errorKey = failure.messageKey }
            } catch {}
        }
    }

    private func save(_ verdict: Verdict, lines: [ChatLine], label: String) -> Hearing {
        let file: CaseFile
        if let caseFile {
            file = caseFile
        } else {
            file = CaseFile(name: "", hiddenNames: "")
            context.insert(file)
        }
        file.name = label.isEmpty ? localized("case_unnamed") : label
        file.hiddenNames = hiddenNames
        file.updatedAt = Date()
        let hearing = Hearing(lines: lines, verdict: verdict)
        context.insert(hearing)
        hearing.caseFile = file
        do { try context.save() } catch { print("❌ save: \(error)") }
        CaseStore.syncWidget(in: context)
        return hearing
    }
}
