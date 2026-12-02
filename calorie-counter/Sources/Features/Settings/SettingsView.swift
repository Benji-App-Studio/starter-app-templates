import StoreKit
import SwiftData
import SwiftUI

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
            Form {
                Section {
                    Stepper(value: $targetDraft, in: TargetMath.minimum...TargetMath.maximum, step: TargetMath.step) {
                        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                            Text("Calories a day")
                            Text(targetDraft, format: .number)
                                .font(Theme.Typeface.figure)
                                .monospacedDigit()
                                .contentTransition(.numericText(value: Double(targetDraft)))
                            Text(model.isCustomTarget ? "Set by you" : "Suggested from your answers")
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.secondary)
                        }
                    }
                    .accessibilityValue("\(targetDraft) kilocalories")
                    LabeledContent("Macro split") {
                        HStack(spacing: Theme.Spacing.sm) {
                            Text("P \(Int(macros.protein))")
                            Text("C \(Int(macros.carbs))")
                            Text("F \(Int(macros.fat))")
                        }
                        .font(Theme.Typeface.gramsSmall)
                        .foregroundStyle(Theme.secondary)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("Protein \(Int(macros.protein)) grams, carbs \(Int(macros.carbs)) grams, fat \(Int(macros.fat)) grams")
                    }
                    if model.isCustomTarget {
                        Button("Back to the suggested \(model.suggestedTarget.formatted()) kcal", systemImage: "arrow.uturn.backward", action: useSuggestedTarget)
                    }
                } header: {
                    Text("Daily target")
                } footer: {
                    Text("Protein, carbs and fat follow a 30, 40 and 30 percent split of your calories.")
                }

                Section("Appearance") {
                    Picker("Theme", selection: $model.appearance) {
                        ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                    }
                }

                Section("Subscription") {
                    LabeledContent("Status", value: model.entitled ? "Active" : "Not subscribed")
                    Button(store.isWorking ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise", action: restore)
                        .disabled(store.isWorking)
                    Button("Manage subscription", systemImage: "creditcard") { showsManage = true }
                }

                Section("About") {
                    Button("Terms of use", systemImage: "doc.text") { openURL(AppConfig.termsURL) }
                    Button("Privacy policy", systemImage: "hand.raised") { openURL(AppConfig.privacyURL) }
                    Button("Rate the app", systemImage: "star") { requestReview() }
                    Button("Contact us", systemImage: "envelope") { openURL(contactURL) }
                    LabeledContent("Version", value: "\(AppConfig.version) (\(AppConfig.build))")
                }

                Section("Data") {
                    Button("Delete all food logs", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                        .confirmationDialog("Delete every food log?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                            Button("Delete", role: .destructive, action: deleteLogs)
                        } message: {
                            Text("Your target and settings stay. This cannot be undone.")
                        }
                }

                #if DEBUG
                Section("Development") {
                    Button("Load sample data", systemImage: "tray.and.arrow.down", action: loadSampleData)
                    Button("Reset app", systemImage: "arrow.counterclockwise", role: .destructive) { confirmsReset = true }
                        .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                            Button("Reset", role: .destructive, action: reset)
                        } message: {
                            Text("Clears onboarding, your target and the mock subscription. Your food logs stay.")
                        }
                }
                #endif
            }
            .headerProminence(.increased)
            .textCase(nil)
            .foregroundStyle(Theme.ink)
            .scrollContentBackground(.hidden)
            .background(Theme.paper)
            .navigationTitle("Settings")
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

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)")!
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
