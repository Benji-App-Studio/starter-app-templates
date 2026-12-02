import StoreKit
import SwiftData
import SwiftUI

/// Budget settings first (monthly total, reset day, currency, delete all), then the rows every
/// template keeps: Theme, Status, Restore, Manage subscription, Terms, Privacy, Rate, Contact, Version.
/// The page is ruled like the rest of the ledger: a serif masthead, serif section titles, ruled rows
/// with one symbol column, and the monthly budget written out as the sum of its limits.
struct SettingsView: View {
    let openBudgets: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Query(sort: \CategoryBudget.position) private var budgets: [CategoryBudget]
    @State private var startDay = 1
    @State private var showsManage = false
    @State private var notice: Notice?
    @State private var confirmsDeleteAll = false
    @State private var confirmsReset = false

    var body: some View {
        @Bindable var model = model

        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                ScreenHeader(title: "Settings", subtitle: AppConfig.name)

                SettingsSection(title: "Budget") {
                    BudgetLimits(budgets: budgets, currency: model.currency, openBudgets: openBudgets)

                    SettingsRow(title: "Month starts on", symbol: "calendar", speaksTitle: false) {
                        Picker("Month starts on", selection: $startDay) {
                            ForEach(BudgetPeriod.startDays, id: \.self) { day in
                                Text("The \(BudgetPeriod.ordinal(day))").tag(day)
                            }
                        }
                        .settingsMenu()
                    }

                    SettingsRow(title: "Currency", symbol: "banknote", speaksTitle: false) {
                        Picker("Currency", selection: $model.currency) {
                            ForEach(Money.currencies, id: \.self) { code in
                                Text("\(Money.symbol(code)) \(code)").tag(code)
                            }
                        }
                        .settingsMenu()
                    }

                    Button { confirmsDeleteAll = true } label: {
                        SettingsRow(title: "Delete all expenses", symbol: "trash", isDestructive: true)
                    }
                    .buttonStyle(RowPressStyle())
                    .confirmationDialog("Delete all expenses?", isPresented: $confirmsDeleteAll, titleVisibility: .visible) {
                        Button("Delete", role: .destructive, action: deleteAll)
                    } message: {
                        Text("Every expense goes, and budgets return to your onboarding plan.")
                    }
                }

                SettingsSection(title: "Appearance") {
                    SettingsRow(title: "Theme", symbol: "circle.lefthalf.filled", speaksTitle: false) {
                        Picker("Theme", selection: $model.appearance) {
                            ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                        }
                        .settingsMenu()
                    }
                }

                SettingsSection(title: "Subscription") {
                    SettingsRow(title: "Status", symbol: "checkmark.seal") {
                        Text(model.entitled ? "Active" : "Not subscribed")
                            .font(Theme.Typeface.body)
                            .foregroundStyle(model.entitled ? Theme.accent : Theme.secondary)
                    }
                    .accessibilityElement(children: .combine)

                    Button(action: restore) {
                        SettingsRow(title: store.isWorking ? "Restoring" : "Restore purchases", symbol: "arrow.clockwise")
                    }
                    .buttonStyle(RowPressStyle())
                    .disabled(store.isWorking)

                    Button { showsManage = true } label: {
                        SettingsRow(title: "Manage subscription", symbol: "creditcard")
                    }
                    .buttonStyle(RowPressStyle())
                }

                SettingsSection(title: "About") {
                    Button { openURL(AppConfig.termsURL) } label: {
                        SettingsRow(title: "Terms of use", symbol: "doc.text")
                    }
                    .buttonStyle(RowPressStyle())
                    Button { openURL(AppConfig.privacyURL) } label: {
                        SettingsRow(title: "Privacy policy", symbol: "hand.raised")
                    }
                    .buttonStyle(RowPressStyle())
                    Button { requestReview() } label: {
                        SettingsRow(title: "Rate the app", symbol: "star")
                    }
                    .buttonStyle(RowPressStyle())
                    Button(action: contact) {
                        SettingsRow(title: "Contact us", symbol: "envelope")
                    }
                    .buttonStyle(RowPressStyle())
                    SettingsRow(title: "Version", symbol: "info.circle") {
                        Text("\(AppConfig.version) (\(AppConfig.build))")
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.secondary)
                            .monospacedDigit()
                    }
                    .accessibilityElement(children: .combine)
                }

                #if DEBUG
                SettingsSection(title: "Development") {
                    Button(action: loadSample) {
                        SettingsRow(title: "Load sample data", symbol: "tray.and.arrow.down", detail: "Six months of expenses, for screenshots")
                    }
                    .buttonStyle(RowPressStyle())
                    Button { confirmsReset = true } label: {
                        SettingsRow(title: "Reset app", symbol: "arrow.counterclockwise", isDestructive: true)
                    }
                    .buttonStyle(RowPressStyle())
                    .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                        Button("Reset", role: .destructive, action: resetApp)
                    } message: {
                        Text("Clears onboarding, the mock subscription, expenses and settings.")
                    }
                }
                #endif
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollIndicators(.hidden)
        .scrollEdgeEffectStyle(.hard, for: .top)
        .background(Theme.paper)
        .onAppear { startDay = model.startDay }
        .onChange(of: startDay) { _, day in
            if day != model.startDay { model.periodStartDay = day }
        }
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .noticeAlert($notice)
    }

    private func restore() {
        Task { notice = await store.restore() }
    }

    /// Opens a mail draft; with no mail account on the phone, says where to write instead.
    private func contact() {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let noMail = Notice(title: "No mail app set up", message: "Write to \(AppConfig.supportEmail) from any email app.")
        guard let url = URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)") else {
            notice = noMail
            return
        }
        openURL(url) { accepted in
            if !accepted { notice = noMail }
        }
    }

    private func deleteAll() {
        do {
            try LedgerStore.deleteAll(context, reseedWith: model.plan)
        } catch {
            notice = Notice(title: "Could not delete", message: "Your expenses are still here. Try again, and if it keeps failing, close and reopen the app.")
        }
    }

    private func loadSample() {
        // Six whole months of history: the budget covers whole months, not just the days since onboarding.
        model.startedAt = nil
        SampleData.load(into: context, period: model.period())
    }

    private func resetApp() {
        do {
            try LedgerStore.deleteAll(context, reseedWith: nil)
        } catch {
            notice = Notice(title: "Could not reset", message: "Your data could not be cleared. Try again.")
            return
        }
        store.resetMock()
        model.reset()
    }
}
