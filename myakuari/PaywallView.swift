//
//  PaywallView.swift
//  myakuari
//

import StoreKit
import SwiftData
import SwiftUI

struct PaywallView: View {
    @ObservedObject private var store = Store.shared
    @AppStorage(Chances.proKey) private var isPro = false
    @AppStorage(Chances.ticketKey) private var tickets = 0
    @State private var busy = false
    @State private var messageKey: String?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    Text("pay_title").font(Theme.rounded(24, .heavy)).foregroundColor(Theme.ink)
                        .multilineTextAlignment(.center)
                    Text("pay_free").font(.system(size: 14)).foregroundColor(Theme.sub).multilineTextAlignment(.center)

                    if let p = store.tickets {
                        plan(title: "pay_tickets", detail: "pay_tickets_sub",
                             price: p.displayPrice, action: "pay_buy") { buy(p) }
                    }
                    if let p = store.pro {
                        if isPro {
                            Label("pay_active", systemImage: "checkmark.seal.fill")
                                .font(Theme.rounded(17)).foregroundColor(Theme.pinkText).card()
                        } else {
                            plan(title: "pay_pro", detail: "pay_pro_sub",
                                 price: localized("pay_per_month", p.displayPrice), action: "pay_subscribe") { buy(p) }
                        }
                    }
                    if store.tickets == nil && store.pro == nil {
                        if store.loadFailed {
                            Text("pay_unavailable").foregroundColor(Theme.sub)
                            Button("pay_retry") { Task { await store.loadProducts() } }
                        } else {
                            ProgressView().padding()
                        }
                    }
                    if let messageKey {
                        Text(LocalizedStringKey(messageKey)).font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Theme.ink).multilineTextAlignment(.center)
                    }
                    if tickets > 0 {
                        ChipView(text: localized("pay_left", tickets))
                    }

                    Text("pay_terms").font(.system(size: 12)).foregroundColor(Theme.sub).lineSpacing(3)
                    SubscriptionLinks()
                }
                .padding(20)
            }
            .background(AppBackground())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("pay_close") { dismiss() } }
            }
            .disabled(busy)
        }
        .tint(Theme.pinkText)
        .task { if store.tickets == nil && store.pro == nil { await store.loadProducts() } }
    }

    private func plan(title: LocalizedStringKey, detail: LocalizedStringKey, price: String,
                      action: String, tap: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(title).font(Theme.rounded(18, .heavy)).foregroundColor(Theme.ink)
                Spacer()
                Text(price).font(Theme.rounded(18, .heavy)).foregroundColor(Theme.pinkText)
            }
            Text(detail).font(.system(size: 14)).foregroundColor(Theme.ink).lineSpacing(3)
            Button(action: tap) { PrimaryButtonLabel(title: localized(action)) }
        }
        .card()
    }

    private func buy(_ product: Product) {
        busy = true
        messageKey = nil
        Task {
            switch await store.buy(product) {
            case .success:   messageKey = "pay_done"
            case .pending:   messageKey = "pay_pending"
            case .failed:    messageKey = "pay_failed"
            case .cancelled: break
            }
            busy = false
        }
    }
}

struct SubscriptionLinks: View {
    @State private var restoring = false

    var body: some View {
        VStack(spacing: 6) {
            Button("pay_restore") {
                restoring = true
                Task {
                    await Store.shared.restore()
                    restoring = false
                }
            }
            .disabled(restoring)
            .frame(minHeight: 40)
            Button("pay_manage") {
                guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene else { return }
                Task { try? await AppStore.showManageSubscriptions(in: scene) }
            }
            .frame(minHeight: 40)
            HStack(spacing: 20) {
                Link("pay_eula", destination: Links.terms)
                Link("settings_privacy", destination: Links.privacy)
            }
            .frame(minHeight: 40)
        }
        .font(.system(size: 14, weight: .semibold))
        .foregroundColor(Theme.pinkText)
    }
}

struct SettingsView: View {
    @Environment(\.modelContext) private var context
    @Query private var files: [CaseFile]
    @State private var showPaywall = false
    @State private var confirmDelete = false
    @ObservedObject private var adConsent = AdConsent.shared

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                Button { showPaywall = true } label: {
                    SecondaryButtonLabel(title: localized("pay_title"), systemImage: "ticket")
                }
                SubscriptionLinks().card()
                VStack(spacing: 4) {
                    Link(destination: Links.review) {
                        Text("settings_review").frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .accessibilityIdentifier("settings_review")
                    Divider()
                    Link(destination: Links.support) {
                        Text("settings_support").frame(maxWidth: .infinity, minHeight: 44)
                    }
                    if adConsent.needsOptions {
                        Divider()
                        Button { Task { await adConsent.showOptions() } } label: {
                            Text("settings_ads").frame(maxWidth: .infinity, minHeight: 44)
                        }
                        .accessibilityIdentifier("settings_ads")
                    }
                }
                .font(.system(size: 14, weight: .semibold)).foregroundColor(Theme.pinkText).card()
                VStack(alignment: .leading, spacing: 8) {
                    Text("settings_data").font(.system(size: 14)).foregroundColor(Theme.ink).lineSpacing(3)
                    Button("settings_delete_all", role: .destructive) { confirmDelete = true }
                        .font(.system(size: 14, weight: .semibold))
                        .disabled(files.isEmpty)
                        .frame(minHeight: 40)
                }
                .card()
            }
            .padding(20)
        }
        .background(AppBackground())
        .navigationTitle("settings_title")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showPaywall) { PaywallView() }
        .confirmationDialog("case_delete_confirm", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("settings_delete_all", role: .destructive) {
                for file in files { CaseStore.delete(file, in: context) }
            }
        }
    }
}
