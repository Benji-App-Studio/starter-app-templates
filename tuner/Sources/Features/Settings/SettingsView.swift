import AVFoundation
import StoreKit
import SwiftData
import SwiftUI

/// Settings: the tuner (reference pitch, left-hand mode, haptics, microphone), practice (reminder,
/// streak goal), the subscription, about, data, and in debug builds Load sample data and Reset app.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Environment(\.scenePhase) private var scenePhase

    @State private var reminderOn = false
    @State private var permission: NotificationPermission?
    @State private var microphone = MicrophoneInput.permission
    @State private var showsManage = false
    @State private var notice: Notice?
    @State private var confirmsDeleteData = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var confirmsResetApp = false
    @State private var resets = 0
    @State private var loads = 0

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            List {
                if !model.entitled {
                    Section {
                        proBanner
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }
                Section {
                    if typeSize.isAccessibilitySize {
                        // Beside the stepper there is no room for the words at these sizes.
                        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                            Label("Reference A4", systemImage: "tuningfork")
                            Stepper(value: $model.referencePitch, in: 432...446) {
                                Text("\(model.referencePitch) Hz").monospacedDigit().foregroundStyle(Theme.ink)
                            }
                            .accessibilityLabel("Reference A4")
                            .accessibilityValue("\(model.referencePitch) Hz")
                            .accessibilityIdentifier("settings-pitch")
                        }
                    } else {
                        Stepper(value: $model.referencePitch, in: 432...446) {
                            // An HStack, not LabeledContent: inside a Stepper that stacks the icon
                            // above the title.
                            HStack {
                                Label("Reference A4", systemImage: "tuningfork")
                                Spacer(minLength: Theme.Spacing.xs)
                                Text("\(model.referencePitch) Hz").monospacedDigit().foregroundStyle(Theme.ink)
                            }
                        }
                        .accessibilityIdentifier("settings-pitch")
                    }
                    Toggle(isOn: $model.leftHanded) {
                        Label("Left-hand mode", systemImage: "hand.raised")
                    }
                    .accessibilityIdentifier("settings-left")
                    Toggle(isOn: $model.hapticsOn) {
                        Label("Haptics", systemImage: "iphone.radiowaves.left.and.right")
                    }
                    Button(action: openSystemSettings) {
                        LabeledContent {
                            Text(microphoneText).foregroundStyle(microphone == .granted ? Theme.success : Theme.muted)
                        } label: {
                            Label("Access microphone", systemImage: "mic")
                        }
                    }
                    .accessibilityIdentifier("settings-mic")
                } header: {
                    Text("Tuner")
                } footer: {
                    Text("Left-hand mode mirrors the headstock and chord diagrams. Haptics tap when a string reaches tune and on answers in the chord game.")
                }

                Section {
                    Toggle(isOn: $reminderOn) {
                        Label("Daily practice reminder", systemImage: "bell")
                    }
                    .accessibilityIdentifier("settings-reminder")
                    if reminderOn {
                        DatePicker(selection: $model.reminder.time, displayedComponents: .hourAndMinute) {
                            Label("Time", systemImage: "clock")
                        }
                    }
                    Picker(selection: $model.streakGoal) {
                        Text("Not set").tag(0)
                        ForEach(StreakGoal.all) { goal in
                            Text("\(goal.days) days · \(goal.label)").tag(goal.days)
                        }
                    } label: {
                        Label("Streak goal", systemImage: "flame")
                    }
                } header: {
                    Text("Practice")
                } footer: {
                    if permission == .needsSettings {
                        NotificationsOffNote(onOpenSettings: openSystemSettings)
                    }
                }

                Section("Subscription") {
                    LabeledContent {
                        Text(model.entitled ? "Pro" : "Free").foregroundStyle(model.entitled ? Theme.success : Theme.muted)
                    } label: {
                        Label("Status", systemImage: "checkmark.seal")
                    }
                    Button { Task { notice = await store.restore() } } label: {
                        Label(store.isRestoring ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise")
                    }
                    .disabled(store.isWorking)
                    Button { showsManage = true } label: {
                        Label("Manage subscription", systemImage: "creditcard")
                    }
                }

                Section("About") {
                    Button { openURL(AppConfig.termsURL) } label: { Label("Terms of use", systemImage: "doc.text") }
                    Button { openURL(AppConfig.privacyURL) } label: { Label("Privacy policy", systemImage: "hand.raised.fill") }
                    Button { requestReview() } label: { Label("Rate the app", systemImage: "star") }
                    Button { if let url = AppConfig.contactURL { openURL(url) } } label: { Label("Contact us", systemImage: "envelope") }
                    LabeledContent {
                        Text("\(AppConfig.version) (\(AppConfig.build))").monospacedDigit()
                    } label: {
                        Label("Version", systemImage: "info.circle")
                    }
                }

                Section("Data") {
                    Button(role: .destructive) { confirmsDeleteData = true } label: {
                        Label("Delete all data", systemImage: "trash")
                    }
                    .accessibilityIdentifier("settings-delete")
                    .confirmationDialog("Delete all data?", isPresented: $confirmsDeleteData, titleVisibility: .visible) {
                        Button("Delete", role: .destructive, action: deleteData)
                    } message: {
                        Text("Deletes every finished lesson, star and chord game score, and turns the reminder off. This cannot be undone.")
                    }
                }

                #if DEBUG
                Section("Development") {
                    Button {
                        SampleData.load(into: context)
                        loads += 1
                    } label: {
                        Label("Load sample data", systemImage: "chart.bar")
                    }
                    .accessibilityIdentifier("settings-sample")
                    Button(role: .destructive) { confirmsResetApp = true } label: {
                        Label("Reset app", systemImage: "arrow.counterclockwise")
                    }
                    .accessibilityIdentifier("settings-reset")
                    .confirmationDialog("Reset app?", isPresented: $confirmsResetApp, titleVisibility: .visible) {
                        Button("Reset", role: .destructive, action: resetApp)
                    } message: {
                        Text("Clears onboarding, preferences, the reminder and the mock subscription. Lessons and scores stay.")
                    }
                }
                #endif
            }
            .font(Theme.Typeface.body)
            .tint(Theme.accent)
            .foregroundStyle(Theme.ink)
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Settings")
        }
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .noticeAlert($notice)
        .sensoryFeedback(.warning, trigger: resets)
        .sensoryFeedback(.success, trigger: loads)
        .sensoryFeedback(.selection, trigger: reminderOn)
        .sensoryFeedback(.selection, trigger: model.referencePitch)
        .onAppear { reminderOn = model.reminder.isOn }
        .task { await refreshPermissions() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { await refreshPermissions() } }
        }
        .onChange(of: reminderOn) { _, on in applyReminder(on) }
        .onChange(of: model.reminder) { _, reminder in
            Task { await Reminders.applyDaily(reminder) }
        }
    }

    /// The way into the plans for free users: the crown, what Pro adds and a chevron.
    private var proBanner: some View {
        Button { model.presentPaywall() } label: {
            HStack(spacing: Theme.Spacing.md) {
                Image("ArtCrown")
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.thumb, height: Theme.Size.thumb)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Unlock \(AppConfig.name) Pro")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text("Every tuning, all six courses and every chord game.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: Theme.Spacing.xs)
                Image(systemName: "chevron.right")
                    .font(Theme.Typeface.caption.weight(.bold))
                    .foregroundStyle(Theme.gold)
            }
            .padding(Theme.Spacing.md)
            .background(
                LinearGradient(colors: [Theme.gold.opacity(0.22), Theme.surface], startPoint: .leading, endPoint: .trailing),
                in: .rect(cornerRadius: Theme.Radius.card)
            )
            .overlay(RoundedRectangle(cornerRadius: Theme.Radius.card).stroke(Theme.gold.opacity(0.45), lineWidth: Theme.Stroke.hairline))
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
        .accessibilityIdentifier("settings-upgrade")
    }

    private var microphoneText: String {
        switch microphone {
        case .granted: "Allowed"
        case .denied: "Off"
        default: "Not asked"
        }
    }

    private func refreshPermissions() async {
        permission = await Reminders.currentPermission()
        microphone = MicrophoneInput.permission
    }

    private func openSystemSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
    }

    private func applyReminder(_ on: Bool) {
        guard on != model.reminder.isOn else { return }
        guard on else {
            model.reminder.isOn = false
            return
        }
        Task {
            let result = await Reminders.requestPermission()
            permission = result == .denied ? .needsSettings : result
            if result == .granted {
                model.reminder.isOn = true
            } else {
                reminderOn = false
            }
        }
    }

    private func deleteData() {
        DataReset.deleteAll(in: context)
        model.reminder.isOn = false
        reminderOn = false
        resets += 1
    }

    private func resetApp() {
        store.resetMock()
        Reminders.cancelAll()
        model.reset()
    }
}
