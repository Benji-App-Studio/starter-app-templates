import StoreKit
import SwiftData
import SwiftUI

/// Printed like the rest of the label: the daily target as a boxed plan card, then ruled groups.
/// Rows every template keeps (Theme, Status, Restore, Manage subscription, Terms, Privacy, Rate,
/// Contact, Version, Reset in debug), plus the daily target, the macro split and deleting the logs.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @State private var targetDraft = TargetMath.minimum
    @State private var showsManage = false
    @State private var notice: Notice?
    @State private var confirmsDelete = false
    @State private var confirmsReset = false

    var body: some View {
        @Bindable var model = model
        let macros = model.macroTargets
        NavigationStack {
            List {
                DiaryHeader(title: "Settings")
                    .labelRow(top: Theme.Spacing.xs)

                PlanCard(
                    target: $targetDraft,
                    macros: macros,
                    isCustom: model.isCustomTarget,
                    suggested: model.suggestedTarget,
                    onUseSuggested: useSuggestedTarget
                )
                .labelRow(top: Theme.Spacing.lg)

                SettingsHeading(title: "Appearance")
                    .labelRow(top: Theme.Spacing.xl)
                SettingsLine(systemImage: "circle.lefthalf.filled") {
                    Text("Theme")
                } trailing: {
                    Picker("Theme", selection: $model.appearance) {
                        ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                    }
                    .labelsHidden()
                    .pickerStyle(.menu)
                    .tint(Theme.ink)
                }
                .labelRow()

                SettingsHeading(title: "Subscription")
                    .labelRow(top: Theme.Spacing.xl)
                SettingsLine(systemImage: "checkmark.seal") {
                    Text("Status")
                } trailing: {
                    Text(model.entitled ? "Active" : "Not subscribed")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                }
                .accessibilityElement(children: .combine)
                .labelRow()
                SettingsRow(title: store.isWorking ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise", action: restore)
                    .disabled(store.isWorking)
                    .labelRow()
                SettingsRow(title: "Manage subscription", systemImage: "creditcard", trailingImage: "chevron.right") { showsManage = true }
                    .labelRow()

                SettingsHeading(title: "About")
                    .labelRow(top: Theme.Spacing.xl)
                SettingsRow(title: "Terms of use", systemImage: "doc.text", trailingImage: "arrow.up.right") { openURL(AppConfig.termsURL) }
                    .labelRow()
                SettingsRow(title: "Privacy policy", systemImage: "hand.raised", trailingImage: "arrow.up.right") { openURL(AppConfig.privacyURL) }
                    .labelRow()
                SettingsRow(title: "Rate the app", systemImage: "star") { requestReview() }
                    .labelRow()
                SettingsRow(title: "Contact us", systemImage: "envelope", trailingImage: "arrow.up.right") { openURL(AppConfig.contactURL) }
                    .labelRow()
                SettingsLine(systemImage: "info.circle") {
                    Text("Version")
                } trailing: {
                    Text("\(AppConfig.version) (\(AppConfig.build))")
                        .font(Theme.Typeface.gramsSmall)
                        .foregroundStyle(Theme.secondary)
                }
                .accessibilityElement(children: .combine)
                .labelRow()

                SettingsHeading(title: "Data")
                    .labelRow(top: Theme.Spacing.xl)
                SettingsRow(title: "Delete all food logs", systemImage: "trash", isDestructive: true) { confirmsDelete = true }
                    .confirmationDialog("Delete every food log?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                        Button("Delete", role: .destructive, action: deleteLogs)
                    } message: {
                        Text("Your target and settings stay. This cannot be undone.")
                    }
                    .labelRow()

                #if DEBUG
                SettingsHeading(title: "Development")
                    .labelRow(top: Theme.Spacing.xl)
                SettingsRow(title: "Load sample data", systemImage: "tray.and.arrow.down", action: loadSampleData)
                    .labelRow()
                SettingsRow(title: "Reset app", systemImage: "arrow.counterclockwise", isDestructive: true) { confirmsReset = true }
                    .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                        Button("Reset", role: .destructive, action: reset)
                    } message: {
                        Text("Clears onboarding, your target and the mock subscription. Your food logs stay.")
                    }
                    .labelRow()
                #endif

                Color.clear
                    .frame(height: Theme.Spacing.xl)
                    .labelRow()
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(Theme.paper)
            .environment(\.defaultMinListRowHeight, 1)
            // A solid paper edge under the status bar, so scrolled rows never show behind the clock.
            .scrollEdgeEffectStyle(.hard, for: .top)
            .toolbar(.hidden, for: .navigationBar)
            .manageSubscriptionsSheet(isPresented: $showsManage)
            .noticeAlert($notice)
            .onAppear { targetDraft = model.dailyTarget }
            .onChange(of: model.dailyTarget) { _, new in targetDraft = new }
            .onChange(of: targetDraft) { _, new in
                if new != model.dailyTarget { model.setDailyTarget(new) }
            }
            .sensoryFeedback(.selection, trigger: model.calorieTarget)
        }
    }

    private func useSuggestedTarget() {
        model.setDailyTarget(nil)
    }

    private func restore() {
        Task { notice = await store.restore() }
    }

    private func deleteLogs() {
        do {
            try SampleData.deleteAllLogs(in: context)
        } catch {
            notice = Notice(title: "Could not delete", message: "Your food logs are unchanged. Try again.")
        }
    }

    private func loadSampleData() {
        do {
            try SampleData.load(into: context)
            notice = Notice(title: "Sample data loaded", message: "Twelve days of meals, ending today.")
        } catch {
            notice = Notice(title: "Could not load sample data", message: "Try again.")
        }
    }

    private func reset() {
        store.resetMock()
        model.reset()
    }
}
