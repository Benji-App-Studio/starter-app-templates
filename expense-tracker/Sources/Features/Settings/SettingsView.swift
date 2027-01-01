import StoreKit
import SwiftData
import SwiftUI

/// Everything that can be set, on a card for each subject. In debug builds also sample data and reset.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Query(sort: \Account.order) private var accounts: [Account]
    @Query private var entries: [Entry]
    @State private var showsManage = false
    @State private var locked: PremiumFeature?
    @State private var notice: Notice?
    @State private var confirmsDelete = false
    @State private var confirmsReset = false

    /// A lifetime purchase has nothing to manage; a subscription does.
    private var sellsSubscription: Bool { PaywallConfig.plans.contains { $0.id != .lifetime } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    time
                    writing
                    look
                    premium
                    data
                    help
                    #if DEBUG
                    development
                    #endif
                }
                .tint(Theme.accentInk)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.xxl)
            }
            .sheetBar("Settings") { dismiss() }
            .pricePage($locked)
            .manageSubscriptionsSheet(isPresented: $showsManage)
            .noticeAlert($notice)
            .alert("Delete all data?", isPresented: $confirmsDelete) {
                Button("Delete everything", role: .destructive, action: deleteAll)
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Every entry, account, envelope and category of yours goes. You cannot get them back. Your settings and your purchase stay.")
            }
            .alert("Reset the app?", isPresented: $confirmsReset) {
                Button("Reset", role: .destructive, action: resetApp)
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("The first run, all data, the settings and the practice purchase start again.")
            }
            .sensoryFeedback(.warning, trigger: confirmsDelete || confirmsReset) { _, new in new && model.haptics }
        }
    }

    private func section<Content: View>(_ title: String, note: String? = nil, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            GroupTitle(title)
            VStack(spacing: 0) { content() }
                .rowsCard()
            if let note {
                Text(note)
                    .font(Theme.Typeface.footnote)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Theme.Spacing.md)
            }
        }
    }

    private func button(_ title: String, symbol: String, tint: Color = Theme.accentInk, chevron: Bool = true, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Row(title: title, symbol: symbol, tint: tint, isMark: true) { if chevron { Chevron() } }
        }
        .buttonStyle(PressStyle())
    }

    private func toggle(_ title: String, symbol: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: symbol)
                    .font(.system(size: 17))
                    .foregroundStyle(Theme.accentInk)
                    .frame(width: 24)
                    .accessibilityHidden(true)
                Text(title).font(Theme.Typeface.body).foregroundStyle(Theme.ink)
            }
        }
        .tint(Theme.accent)
        .frame(minHeight: Theme.Size.row)
    }

    private var rule: some View { RowRule(inset: 36) }

    private var time: some View {
        @Bindable var model = model
        return section("Envelopes", note: "With Carry over on, what is left stays in its envelope, and what you spent too much is taken off.") {
            NavigationLink { CategoriesView() } label: {
                Row(title: "Categories", symbol: "square.grid.2x2", tint: Theme.accentInk, isMark: true) { Chevron() }
            }
            .buttonStyle(PressStyle())
            rule
            Row(title: "Filled again", symbol: "arrow.trianglehead.2.clockwise", tint: Theme.accentInk) {
                Picker("Filled again", selection: $model.frequency) {
                    ForEach(BudgetFrequency.allCases) { Text($0.title).tag($0) }
                }
            }
            rule
            Row(title: "First day of the month", symbol: "calendar", tint: Theme.accentInk) {
                Picker("First day of the month", selection: $model.monthStartDay) {
                    ForEach(1...28, id: \.self) { Text($0, format: .number).tag($0) }
                }
            }
            rule
            Row(title: "First day of the week", symbol: "calendar.day.timeline.left", tint: Theme.accentInk) {
                Picker("First day of the week", selection: $model.firstWeekday) {
                    ForEach(1...7, id: \.self) { Text(Calendar.current.standaloneWeekdaySymbols[$0 - 1]).tag($0) }
                }
            }
            if model.frequency == .fortnight {
                rule
                toggle("Start one week later", symbol: "arrow.forward.to.line", isOn: $model.shiftsFortnight)
            }
            rule
            toggle("Carry over", symbol: "tray.full", isOn: $model.carryOver)
        }
    }

    private var writing: some View {
        @Bindable var model = model
        return section("Entries") {
            NavigationLink { CurrencyList(selection: $model.currency) } label: {
                Row(title: "Currency", symbol: "banknote", tint: Theme.accentInk) { RowValue(text: model.currency, symbol: "chevron.right") }
            }
            .buttonStyle(PressStyle())
            rule
            Row(title: "Usual account", symbol: "building.columns", tint: Theme.accentInk) {
                Picker("Usual account", selection: usualAccount) {
                    ForEach(accounts) { Text($0.name).tag(Optional($0.id.uuidString)) }
                }
            }
            rule
            toggle("New entries are paid", symbol: "checkmark.circle", isOn: $model.paidByDefault)
            rule
            toggle("Show cents", symbol: "textformat.123", isOn: $model.decimals)
        }
    }

    private var look: some View {
        @Bindable var model = model
        return section("App") {
            Row(title: "Look", symbol: "circle.lefthalf.filled", tint: Theme.accentInk) {
                Picker("Look", selection: $model.appearance) {
                    ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                }
            }
            rule
            toggle("Vibration", symbol: "hand.tap", isOn: $model.haptics)
        }
    }

    private var premium: some View {
        section("Premium") {
            if model.entitled {
                Row(title: "Premium is open", symbol: "seal", tint: Theme.accentInk, isMark: true) { EmptyView() }
            } else {
                button("Get Premium", symbol: "seal") { locked = .everything }
            }
            rule
            button(store.isWorking ? "Looking for it" : "Restore a purchase", symbol: "arrow.clockwise", chevron: false) {
                Task { notice = await store.restore() }
            }
            .disabled(store.isWorking)
            if sellsSubscription {
                rule
                button("Manage the subscription", symbol: "creditcard") { showsManage = true }
            }
        }
    }

    private var data: some View {
        section("Data") {
            if model.entitled || FreeTier.csvExport {
                ShareLink(item: CSVFile.make(entries: entries, currency: model.currency), preview: SharePreview("\(AppConfig.name) entries.csv")) {
                    Row(title: "Export to CSV", symbol: "tablecells", tint: Theme.accentInk, isMark: true) { Chevron() }
                }
                .buttonStyle(PressStyle())
            } else {
                Button { locked = .csv } label: {
                    Row(title: "Export to CSV", symbol: "tablecells", tint: Theme.accentInk, isMark: true) {
                        Image(systemName: "lock.fill").font(.caption).accessibilityLabel("Premium")
                    }
                }
                .buttonStyle(PressStyle())
            }
            rule
            button("Delete all data", symbol: "trash", tint: Theme.over, chevron: false) { confirmsDelete = true }
        }
    }

    private var help: some View {
        section("Help") {
            NavigationLink { HelpView() } label: {
                Row(title: "Guides and questions", symbol: "book", tint: Theme.accentInk, isMark: true) { Chevron() }
            }
            .buttonStyle(PressStyle())
            rule
            button("Write to us", symbol: "envelope") { Support.contact(openURL: openURL) { notice = $0 } }
            rule
            button("Rate the app", symbol: "star") { requestReview() }
            rule
            button("Privacy policy", symbol: "hand.raised") { openURL(AppConfig.privacyURL) }
            rule
            button("Terms of use", symbol: "doc.text") { openURL(AppConfig.termsURL) }
            rule
            Row(title: "Version", symbol: "info.circle", tint: Theme.accentInk) {
                Text("\(AppConfig.version) (\(AppConfig.build))").monospacedDigit()
            }
            .accessibilityElement(children: .combine)
        }
    }

    #if DEBUG
    private var development: some View {
        section("Development") {
            button("Load sample data", symbol: "tray.and.arrow.down", chevron: false) {
                SampleData.load(into: context)
                model.didDeleteData()
                dismiss()
            }
            rule
            button("Reset the app", symbol: "arrow.counterclockwise", tint: Theme.over, chevron: false) { confirmsReset = true }
        }
    }
    #endif

    /// The picker needs a real account to show: the first one, until someone chooses.
    private var usualAccount: Binding<String?> {
        Binding(get: {
            accounts.contains { $0.id.uuidString == model.defaultAccountID } ? model.defaultAccountID : accounts.first?.id.uuidString
        }, set: { model.defaultAccountID = $0 })
    }

    private func deleteAll() {
        model.didDeleteData()
        do {
            try LedgerStore.deleteAll(context)
            model.manualBudget = 0
            model.autoBudget = true
            dismiss()
        } catch {
            notice = Notice(title: "Could not delete", message: "Your data is still here. Try again. If it does not work, close the app and open it again.")
        }
    }

    private func resetApp() {
        do {
            try LedgerStore.deleteAll(context)
        } catch {
            notice = Notice(title: "Could not reset", message: "Your data could not be cleared. Try again.")
            return
        }
        dismiss()
        store.resetMock()
        // The sheet goes down first, and then the whole page goes into its envelope.
        Task {
            try? await Task.sleep(for: Motion.editorCloses)
            model.reset()
        }
    }
}
