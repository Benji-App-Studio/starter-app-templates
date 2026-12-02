import StoreKit
import SwiftData
import SwiftUI

/// Budget settings first (monthly total, reset day, currency, delete all), then the rows every
/// template keeps: Theme, Status, Restore, Manage subscription, Terms, Privacy, Rate, Contact, Version.
/// The page is ruled like the rest of the ledger, no grouped cards.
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

        List {
            ScreenHeader(title: "Settings")
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets(top: Theme.Spacing.md, leading: Theme.Spacing.gutter, bottom: Theme.Spacing.xs, trailing: Theme.Spacing.gutter))
                .listRowBackground(Theme.paper)

            Section {
                Button(action: openBudgets) {
                    HStack(spacing: Theme.Spacing.sm) {
                        VStack(alignment: .leading, spacing: Theme.Spacing.hairline) {
                            SettingsLabel(title: "Monthly budget", symbol: "wallet.bifold")
                            Text("The sum of your category limits")
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.secondary)
                                .padding(.leading, Theme.Size.leadingColumn + Theme.Spacing.sm)
                        }
                        Spacer(minLength: Theme.Spacing.md)
                        MoneyText(cents: budgets.reduce(0) { $0 + $1.limitCents }, currency: model.currency)
                    }
                }
                .accessibilityHint("Opens Budgets")

                Picker(selection: $startDay) {
                    ForEach(BudgetPeriod.startDays, id: \.self) { day in
                        Text("The \(BudgetPeriod.ordinal(day))").tag(day)
                    }
                } label: {
                    SettingsLabel(title: "Month starts on", symbol: "calendar")
                }

                Picker(selection: $model.currency) {
                    ForEach(Money.currencies, id: \.self) { code in
                        Text("\(Money.symbol(code)) \(code)").tag(code)
                    }
                } label: {
                    SettingsLabel(title: "Currency", symbol: "banknote")
                }

                Button { confirmsDeleteAll = true } label: {
                    SettingsLabel(title: "Delete all expenses", symbol: "trash", isDestructive: true)
                }
                .confirmationDialog("Delete all expenses?", isPresented: $confirmsDeleteAll, titleVisibility: .visible) {
                    Button("Delete", role: .destructive, action: deleteAll)
                } message: {
                    Text("Every expense goes, and budgets return to your onboarding plan.")
                }
            } header: {
                SettingsSectionTitle(title: "Budget")
            }
            .listRowBackground(Theme.paper)

            Section {
                Picker(selection: $model.appearance) {
                    ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                } label: {
                    SettingsLabel(title: "Theme", symbol: "circle.lefthalf.filled")
                }
            } header: {
                SettingsSectionTitle(title: "Appearance")
            }
            .listRowBackground(Theme.paper)

            Section {
                LabeledContent {
                    Text(model.entitled ? "Active" : "Not subscribed")
                        .foregroundStyle(model.entitled ? Theme.accent : Theme.secondary)
                } label: {
                    SettingsLabel(title: "Status", symbol: "checkmark.seal")
                }
                Button { Task { notice = await store.restore() } } label: {
                    SettingsLabel(title: store.isWorking ? "Restoring" : "Restore purchases", symbol: "arrow.clockwise")
                }
                .disabled(store.isWorking)
                Button { showsManage = true } label: {
                    SettingsLabel(title: "Manage subscription", symbol: "creditcard")
                }
            } header: {
                SettingsSectionTitle(title: "Subscription")
            }
            .listRowBackground(Theme.paper)

            Section {
                Button { openURL(AppConfig.termsURL) } label: {
                    SettingsLabel(title: "Terms of use", symbol: "doc.text")
                }
                Button { openURL(AppConfig.privacyURL) } label: {
                    SettingsLabel(title: "Privacy policy", symbol: "hand.raised")
                }
                Button { requestReview() } label: {
                    SettingsLabel(title: "Rate the app", symbol: "star")
                }
                Button(action: contact) {
                    SettingsLabel(title: "Contact us", symbol: "envelope")
                }
                LabeledContent {
                    Text("\(AppConfig.version) (\(AppConfig.build))")
                        .foregroundStyle(Theme.secondary)
                        .monospacedDigit()
                } label: {
                    SettingsLabel(title: "Version", symbol: "info.circle")
                }
            } header: {
                SettingsSectionTitle(title: "About")
            }
            .listRowBackground(Theme.paper)

            #if DEBUG
            Section {
                Button(action: loadSample) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.hairline) {
                        SettingsLabel(title: "Load sample data", symbol: "tray.and.arrow.down")
                        Text("Six months of expenses, for screenshots")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                            .padding(.leading, Theme.Size.leadingColumn + Theme.Spacing.sm)
                    }
                }
                Button { confirmsReset = true } label: {
                    SettingsLabel(title: "Reset app", symbol: "arrow.counterclockwise", isDestructive: true)
                }
                .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                    Button("Reset", role: .destructive, action: resetApp)
                } message: {
                    Text("Clears onboarding, the mock subscription, expenses and settings.")
                }
            } header: {
                SettingsSectionTitle(title: "Development")
            }
            .listRowBackground(Theme.paper)
            #endif
        }
        .listStyle(.grouped)
        .scrollContentBackground(.hidden)
        .listRowSeparatorTint(Theme.rule)
        .listSectionSeparatorTint(Theme.rule)
        .background(Theme.paper)
        .tint(Theme.ink)
        .onAppear { startDay = model.startDay }
        .onChange(of: startDay) { _, day in
            if day != model.startDay { model.periodStartDay = day }
        }
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .noticeAlert($notice)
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
