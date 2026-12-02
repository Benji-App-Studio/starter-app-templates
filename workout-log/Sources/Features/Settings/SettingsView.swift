import StoreKit
import SwiftData
import SwiftUI

/// Training (units, rest timer, weekly goal), then the rows every template keeps: Theme, Status,
/// Restore, Manage subscription, Terms, Privacy, Rate, Contact, Version; Delete all workouts; and in
/// debug builds Load sample data and Reset app.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @State private var showsManage = false
    @State private var notice: Notice?
    @State private var confirmsDeleteAll = false
    @State private var confirmsSample = false
    @State private var confirmsReset = false

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            Form {
                Section {
                    ScreenHeader(title: "Settings")
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }

                Section("Training") {
                    LabeledContent {
                        Picker("Units", selection: $model.units) {
                            ForEach(WeightUnit.allCases) { Text($0.rawValue).tag($0) }
                        }
                        .pickerStyle(.segmented)
                        .fixedSize()
                    } label: {
                        SettingsLabel(title: "Units", detail: "Weights are kept in kg and converted", symbol: "scalemass")
                    }
                    Picker(selection: $model.restSeconds) {
                        ForEach(TrainingOptions.restSeconds, id: \.self) { Text("\($0) s").tag($0) }
                    } label: {
                        SettingsLabel(title: "Rest timer", detail: "Starts when you check a set", symbol: "timer")
                    }
                    .pickerStyle(.menu)
                    Picker(selection: $model.weeklyGoal) {
                        ForEach(TrainingOptions.weeklyGoals, id: \.self) { Text(Formats.count($0, "day")).tag($0) }
                    } label: {
                        SettingsLabel(title: "Weekly goal", detail: "Sessions on the week ring", symbol: "circle.dashed")
                    }
                    .pickerStyle(.menu)
                }

                Section("Appearance") {
                    Picker(selection: $model.appearance) {
                        ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                    } label: {
                        SettingsLabel(title: "Theme", symbol: "circle.lefthalf.filled")
                    }
                }

                Section("Subscription") {
                    LabeledContent {
                        Text(model.entitled ? "Active" : "Not subscribed")
                            .foregroundStyle(model.entitled ? Theme.accent : Theme.muted)
                    } label: {
                        SettingsLabel(title: "Status", symbol: "checkmark.seal")
                    }
                    Button(action: restore) {
                        SettingsLabel(title: store.isWorking ? "Restoring…" : "Restore purchases", symbol: "arrow.clockwise")
                    }
                    .disabled(store.isWorking)
                    Button { showsManage = true } label: {
                        SettingsLabel(title: "Manage subscription", symbol: "creditcard")
                    }
                }

                Section("About") {
                    Button { openURL(AppConfig.termsURL) } label: {
                        SettingsLabel(title: "Terms of use", symbol: "doc.text")
                    }
                    Button { openURL(AppConfig.privacyURL) } label: {
                        SettingsLabel(title: "Privacy policy", symbol: "hand.raised")
                    }
                    Button { requestReview() } label: {
                        SettingsLabel(title: "Rate the app", symbol: "star")
                    }
                    Button { openURL(contactURL) } label: {
                        SettingsLabel(title: "Contact us", symbol: "envelope")
                    }
                    LabeledContent {
                        Text("\(AppConfig.version) (\(AppConfig.build))")
                            .foregroundStyle(Theme.muted)
                            .monospacedDigit()
                    } label: {
                        SettingsLabel(title: "Version", symbol: "info.circle")
                    }
                }

                Section("Data") {
                    Button(role: .destructive) { confirmsDeleteAll = true } label: {
                        SettingsLabel(title: "Delete all workouts", symbol: "trash", isDestructive: true)
                    }
                    .confirmationDialog("Delete all workouts?", isPresented: $confirmsDeleteAll, titleVisibility: .visible) {
                        Button("Delete workouts", role: .destructive, action: deleteAll)
                    } message: {
                        Text("Every logged session and record goes. Routines stay. This cannot be undone.")
                    }
                }

                #if DEBUG
                Section("Development") {
                    Button { confirmsSample = true } label: {
                        SettingsLabel(title: "Load sample data", detail: "Five weeks of workouts for screenshots", symbol: "bolt")
                    }
                    .confirmationDialog("Load sample data?", isPresented: $confirmsSample, titleVisibility: .visible) {
                        Button("Load", action: loadSample)
                    } message: {
                        Text("Adds five weeks of finished workouts over your routines.")
                    }
                    Button(role: .destructive) { confirmsReset = true } label: {
                        SettingsLabel(title: "Reset app", symbol: "arrow.counterclockwise", isDestructive: true)
                    }
                    .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                        Button("Reset", role: .destructive, action: resetApp)
                    } message: {
                        Text("Clears onboarding, the mock subscription, routines and workouts.")
                    }
                }
                #endif
            }
            .font(Theme.Typeface.body)
            .foregroundStyle(Theme.ink)
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .toolbar(.hidden, for: .navigationBar)
            .manageSubscriptionsSheet(isPresented: $showsManage)
            .noticeAlert($notice)
        }
    }

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)")!
    }

    private func restore() {
        Task { notice = await store.restore() }
    }

    /// Pops any open workout screen first, then deletes.
    private func deleteAll() {
        model.dataGeneration += 1
        Task {
            try? await Task.sleep(for: Motion.deleteAfterLeaving)
            WorkoutActions.deleteAll(in: context)
        }
    }

    private func loadSample() {
        SampleData.load(model: model, in: context)
        notice = Notice(title: "Sample data loaded", message: "Five weeks of workouts are in your history.")
    }

    /// Back to onboarding first, then the data goes, so no open screen reads a deleted model.
    private func resetApp() {
        model.dataGeneration += 1
        store.resetMock()
        model.reset()
        Task {
            try? await Task.sleep(for: Motion.deleteAfterLeaving)
            WorkoutActions.deleteEverything(in: context)
        }
    }
}
