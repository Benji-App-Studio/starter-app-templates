import StoreKit
import SwiftData
import SwiftUI

/// SETTINGS, opened from Home: preferences, data, premium, support, and (in debug builds) sample data
/// and reset. Every row works; the template's plug-and-play rows (restore, manage, terms, privacy,
/// contact, rate, version, delete data) are all here.
struct SettingsView: View {
    let openTutorial: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Query(sort: \Account.order) private var accounts: [Account]
    @Query private var entries: [Entry]
    @State private var editsBudget = false
    @State private var showsManage = false
    @State private var showsPaywall = false
    @State private var notice: Notice?
    @State private var confirmsDelete = false
    @State private var confirmsReset = false

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    SettingsSection(title: "Budget") {
                        NavigationLink { CategoriesView() } label: {
                            SettingsRow(symbol: "square.grid.2x2", tint: Theme.color(5), title: "Categories")
                        }
                        Button { editsBudget = true } label: {
                            SettingsRow(symbol: "chart.bar", tint: Theme.accent, title: "Budget") {
                                HStack(spacing: Theme.Spacing.xxs) {
                                    Text(model.frequency.title)
                                    SettingsChevron()
                                }
                            }
                        }
                        SettingsRow(symbol: "arrow.uturn.forward", tint: Theme.color(4), title: "Carry over") {
                            Toggle("Carry over", isOn: $model.carryOver).labelsHidden()
                        }
                        Label("Moves what is left (or overspent) in one period into the next.", systemImage: "info.circle")
                            .font(Theme.Typeface.footnote)
                            .foregroundStyle(Theme.secondary)
                            .padding(.vertical, Theme.Spacing.xs)
                        SettingsRow(symbol: "calendar", tint: Theme.color(3), title: "Month start day") {
                            Picker("Month start day", selection: $model.monthStartDay) {
                                ForEach(1...28, id: \.self) { Text($0, format: .number).tag($0) }
                            }
                        }
                        SettingsRow(symbol: "calendar.day.timeline.left", tint: Theme.color(0), title: "First day of week") {
                            Picker("First day of week", selection: $model.firstWeekday) {
                                ForEach(1...7, id: \.self) { Text(Calendar.current.standaloneWeekdaySymbols[$0 - 1]).tag($0) }
                            }
                        }
                    }

                    SettingsSection(title: "Transactions") {
                        NavigationLink { CurrencyList() } label: {
                            SettingsRow(symbol: "dollarsign.circle", tint: Theme.color(6), title: "Currency") {
                                HStack(spacing: Theme.Spacing.xxs) {
                                    Text(model.currency)
                                    SettingsChevron()
                                }
                            }
                        }
                        SettingsRow(symbol: "building.columns", tint: Theme.positive, title: "Default account") {
                            Picker("Default account", selection: $model.defaultAccountID) {
                                ForEach(accounts) { Text($0.name).tag(Optional($0.id.uuidString)) }
                            }
                            .onAppear(perform: settleDefaultAccount)
                        }
                        SettingsRow(symbol: "checkmark.circle", tint: Theme.color(7), title: "Paid by default") {
                            Toggle("Paid by default", isOn: $model.paidByDefault).labelsHidden()
                        }
                        SettingsRow(symbol: "textformat.123", tint: Theme.color(5), title: "Enable decimals") {
                            Toggle("Enable decimals", isOn: $model.decimals).labelsHidden()
                        }
                    }

                    SettingsSection(title: "App") {
                        SettingsRow(symbol: "circle.lefthalf.filled", tint: Theme.ink, title: "Theme") {
                            Picker("Theme", selection: $model.appearance) {
                                ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                            }
                        }
                        SettingsRow(symbol: "hand.tap", tint: Theme.color(1), title: "Haptic feedback") {
                            Toggle("Haptic feedback", isOn: $model.haptics).labelsHidden()
                        }
                    }

                    SettingsSection(title: "Data") {
                        if model.entitled || FreeTier.csvExport {
                            ShareLink(item: CSVFile.make(entries: entries, currency: model.currency),
                                      preview: SharePreview("\(AppConfig.name) transactions.csv")) {
                                SettingsRow(symbol: "square.and.arrow.up", tint: Theme.over, title: "Export CSV")
                            }
                        } else {
                            Button { showsPaywall = true } label: {
                                SettingsRow(symbol: "square.and.arrow.up", tint: Theme.over, title: "Export CSV") {
                                    Image(systemName: "lock.fill").font(.caption)
                                }
                            }
                        }
                        Button { confirmsDelete = true } label: {
                            SettingsRow(symbol: "trash", title: "Delete all data", isDestructive: true) { EmptyView() }
                        }
                    }

                    SettingsSection(title: "Premium") {
                        SettingsRow(symbol: "heart", tint: Theme.accent, title: "Status") {
                            Text(model.entitled ? "Unlocked" : "Free")
                                .foregroundStyle(model.entitled ? Theme.accent : Theme.secondary)
                        }
                        .accessibilityElement(children: .combine)
                        if !model.entitled {
                            Button { showsPaywall = true } label: {
                                SettingsRow(symbol: "sparkles", tint: Theme.color(2), title: "Unlock premium")
                            }
                        }
                        Button(action: restore) {
                            SettingsRow(symbol: "arrow.clockwise", tint: Theme.color(5), title: store.isWorking ? "Restoring…" : "Restore purchase") { EmptyView() }
                        }
                        .disabled(store.isWorking)
                        Button { showsManage = true } label: {
                            SettingsRow(symbol: "creditcard", tint: Theme.color(4), title: "Manage purchases")
                        }
                    }

                    SettingsSection(title: "Support") {
                        Button(action: openTutorial) {
                            SettingsRow(symbol: "graduationcap", tint: Theme.color(6), title: "Tutorial")
                        }
                        Button { Support.contact(openURL: openURL) { notice = $0 } } label: {
                            SettingsRow(symbol: "envelope", tint: Theme.color(1), title: "Help & support")
                        }
                        Button { requestReview() } label: {
                            SettingsRow(symbol: "star", tint: Theme.color(2), title: "Rate the app")
                        }
                        Button { openURL(AppConfig.privacyURL) } label: {
                            SettingsRow(symbol: "hand.raised", tint: Theme.positive, title: "Privacy policy")
                        }
                        Button { openURL(AppConfig.termsURL) } label: {
                            SettingsRow(symbol: "doc.text", tint: Theme.color(6), title: "Terms of use")
                        }
                        SettingsRow(symbol: "info.circle", tint: Theme.secondary, title: "Version") {
                            Text("\(AppConfig.version) (\(AppConfig.build))").monospacedDigit()
                        }
                        .accessibilityElement(children: .combine)
                    }

                    #if DEBUG
                    SettingsSection(title: "Development") {
                        Button(action: loadSample) {
                            SettingsRow(symbol: "tray.and.arrow.down", tint: Theme.color(4), title: "Load sample data") { EmptyView() }
                        }
                        Button { confirmsReset = true } label: {
                            SettingsRow(symbol: "arrow.counterclockwise", title: "Reset app", isDestructive: true) { EmptyView() }
                        }
                    }
                    #endif
                }
                .buttonStyle(PressStyle())
                .tint(Theme.accent)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xxl)
            }
            .sheetBar("Settings") { dismiss() }
            .sheet(isPresented: $editsBudget) { BudgetEditor() }
            .sheet(isPresented: $showsPaywall) { PaywallView { showsPaywall = false } }
            .manageSubscriptionsSheet(isPresented: $showsManage)
            .noticeAlert($notice)
            .sensoryFeedback(trigger: confirmsDelete || confirmsReset) { _, _ in warningFeedback }
            .sensoryFeedback(trigger: failed) { _, _ in errorFeedback }
            .confirmationDialog("Delete all data?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Delete everything", role: .destructive, action: deleteAll)
            } message: {
                Text("Every transaction, account and custom category is deleted. This can't be undone.")
            }
            .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                Button("Reset", role: .destructive, action: resetApp)
            } message: {
                Text("Clears onboarding, the mock purchase, all data and settings.")
            }
        }
    }

    /// A destructive confirm warns as it opens; a failed delete or reset reports an error.
    private var failed: Bool { notice?.title.hasPrefix("Could not") ?? false }
    private var warningFeedback: SensoryFeedback? {
        model.haptics && (confirmsDelete || confirmsReset) ? .warning : nil
    }
    private var errorFeedback: SensoryFeedback? {
        model.haptics && failed ? .error : nil
    }

    private func restore() {
        Task { notice = await store.restore() }
    }

    private func deleteAll() {
        do {
            try LedgerStore.deleteAll(context)
            model.defaultAccountID = nil
        } catch {
            notice = Notice(title: "Could not delete", message: "Your data is still here. Try again, and if it keeps failing, close and reopen the app.")
        }
    }

    private func loadSample() {
        SampleData.load(into: context)
        model.defaultAccountID = nil
        model.budgetPromptAnswered = true
        dismiss()
    }

    private func resetApp() {
        do {
            try LedgerStore.deleteAll(context)
        } catch {
            notice = Notice(title: "Could not reset", message: "Your data could not be cleared. Try again.")
            return
        }
        store.resetMock()
        model.reset()
    }

    /// The picker needs a real account to show; fall back to the first one when none is chosen
    /// or the chosen one was deleted.
    private func settleDefaultAccount() {
        guard !accounts.contains(where: { $0.id.uuidString == model.defaultAccountID }) else { return }
        model.defaultAccountID = accounts.first?.id.uuidString
    }
}
