import StoreKit
import SwiftData
import SwiftUI

/// Settings on the board, not a stock form: the check-in time and the theme as keys you press,
/// then groups set into keys for the rows every template keeps: Reminders, Status, Restore, Manage
/// subscription, Terms, Privacy, Rate, Contact, Version; Delete all habits; and in debug builds
/// Load sample data and Reset app.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @State private var showsManage = false
    @State private var notice: Notice?
    /// Mirrors `model.remindersEnabled`; a flip to on asks through `ReminderSetup` before it sticks.
    @State private var remindersSwitch = false
    @State private var access: NotificationAccess?
    @State private var prompt: ReminderPromptMode?
    @State private var confirmsDeleteAll = false
    @State private var confirmsSample = false
    @State private var confirmsReset = false

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                    ScreenHeader(title: "Settings")

                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        CheckinSection(selection: $model.checkinID, time: model.checkin.formatted)
                        SettingsGroup {
                            SettingsLine(title: "Reminders", detail: remindersDetail, symbol: "bell.fill") {
                                Toggle("Reminders", isOn: $remindersSwitch)
                                    .labelsHidden()
                                    .tint(Theme.accent)
                            }
                            // One element for VoiceOver: the switch, with the line under the title as its hint.
                            .accessibilityRepresentation {
                                Toggle("Reminders", isOn: $remindersSwitch)
                                    .accessibilityHint(remindersDetail)
                            }
                            if isBlocked {
                                Button(action: openSystemSettings) {
                                    SettingsLine(
                                        title: "Allow notifications",
                                        detail: "Opens iOS Settings for \(AppConfig.name)",
                                        symbol: "exclamationmark.triangle.fill",
                                        isDestructive: true
                                    ) {
                                        RowArrow(symbol: "arrow.up.right")
                                    }
                                }
                                .buttonStyle(PressStyle())
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        SettingsHeading(title: "Theme")
                        AppearanceKeys(selection: $model.appearance)
                    }

                    SettingsGroup(title: "Subscription") {
                        SettingsLine(title: "Status", symbol: "checkmark.seal") {
                            Text(model.entitled ? "Active" : "Not subscribed")
                                .font(Theme.Typeface.label)
                                .foregroundStyle(model.entitled ? Theme.accent : Theme.secondary)
                        }
                        .accessibilityElement(children: .combine)
                        Button(action: restore) {
                            SettingsLine(title: store.isWorking ? "Restoring…" : "Restore purchases", symbol: "arrow.clockwise")
                        }
                        .buttonStyle(PressStyle())
                        .disabled(store.isWorking)
                        Button { showsManage = true } label: {
                            SettingsLine(title: "Manage subscription", symbol: "creditcard") {
                                RowArrow(symbol: "chevron.right")
                            }
                        }
                        .buttonStyle(PressStyle())
                    }

                    SettingsAboutGroup()

                    SettingsGroup(title: "Data") {
                        Button { confirmsDeleteAll = true } label: {
                            SettingsLine(title: "Delete all habits", symbol: "trash", isDestructive: true)
                        }
                        .buttonStyle(PressStyle())
                        .confirmationDialog("Delete all habits?", isPresented: $confirmsDeleteAll, titleVisibility: .visible) {
                            Button("Delete all", role: .destructive, action: deleteAll)
                        } message: {
                            Text("Every habit and check-in is removed. This cannot be undone.")
                        }
                    }

                    #if DEBUG
                    SettingsGroup(title: "Development") {
                        Button { confirmsSample = true } label: {
                            SettingsLine(title: "Load sample data", symbol: "square.grid.3x3.fill")
                        }
                        .buttonStyle(PressStyle())
                        .confirmationDialog("Load sample data?", isPresented: $confirmsSample, titleVisibility: .visible) {
                            Button("Load", action: loadSample)
                        } message: {
                            Text("Replaces your habits with five sample habits and a few months of check-ins.")
                        }
                        Button { confirmsReset = true } label: {
                            SettingsLine(title: "Reset app", symbol: "arrow.counterclockwise", isDestructive: true)
                        }
                        .buttonStyle(PressStyle())
                        .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                            Button("Reset", role: .destructive, action: resetApp)
                        } message: {
                            Text("Clears onboarding, the mock subscription, reminders and all habits.")
                        }
                    }
                    #endif
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
                .animation(Motion.step, value: isBlocked)
            }
            .background(Theme.background)
            .scrollEdgeEffectStyle(.hard, for: .top)
            .toolbar(.hidden, for: .navigationBar)
            .manageSubscriptionsSheet(isPresented: $showsManage)
            .noticeAlert($notice)
            .sheet(item: $prompt, onDismiss: refreshAccess) { mode in
                ReminderPromptSheet(mode: mode)
            }
            .onChange(of: remindersSwitch) { _, isOn in
                switchFlipped(isOn)
            }
            .onChange(of: model.remindersEnabled, initial: true) { _, isOn in
                remindersSwitch = isOn
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { refreshAccess() }
            }
            .task { refreshAccess() }
        }
    }

    /// On, but iOS has notifications turned off for the app: say so instead of claiming it works.
    private var isBlocked: Bool {
        model.remindersEnabled && access == .denied
    }

    private var remindersDetail: String {
        if isBlocked { return "Blocked in iOS Settings" }
        return model.remindersEnabled ? "At each habit's time, on its days" : "Off"
    }

    /// The person moved the switch. Off turns reminders off; on goes through the pre-prompt (or the
    /// denied state) unless permission is already there, and the switch falls back until it is.
    private func switchFlipped(_ isOn: Bool) {
        guard isOn != model.remindersEnabled else { return }
        guard isOn else {
            ReminderSetup.disable(model: model)
            return
        }
        Task {
            prompt = await ReminderSetup.begin(model: model, context: context)
            if prompt != nil { remindersSwitch = false }
            refreshAccess()
        }
    }

    private func refreshAccess() {
        Task { access = await ReminderScheduler.access() }
    }

    private func restore() {
        Task { notice = await store.restore() }
    }

    private func openSystemSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            openURL(url)
        }
    }

    private func deleteAll() {
        model.dataGeneration += 1
        HabitActions.deleteAll(in: context)
    }

    private func loadSample() {
        model.dataGeneration += 1
        let plans = SampleData.load(in: context)
        let enabled = model.remindersEnabled
        Task { await ReminderScheduler.syncAll(plans, enabled: enabled) }
    }

    private func resetApp() {
        model.dataGeneration += 1
        HabitActions.deleteAll(in: context)
        store.resetMock()
        model.reset()
    }
}
