import SwiftUI

/// The three local reminders: a daily diary nudge, medication follow-ups and "still going?" for an
/// open record. Turning one on asks iOS for permission first if needed.
struct RemindersView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase

    @State private var dailyOn = false
    @State private var followUpsOn = true
    @State private var ongoingOn = true
    @State private var time = Date.now
    @State private var permission: NotificationPermission?

    var body: some View {
        List {
            Section {
                Toggle(isOn: $dailyOn) {
                    Label("Daily diary reminder", systemImage: "bell")
                }
                if dailyOn {
                    DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                }
            } footer: {
                Text("A gentle nudge to note your day, even when it was a good one.")
            }
            Section {
                Toggle(isOn: $followUpsOn) {
                    Label("Medication follow-ups", systemImage: "pills")
                }
                Toggle(isOn: $ongoingOn) {
                    Label("Still going?", systemImage: "clock.arrow.circlepath")
                }
            } footer: {
                Text("Follow-ups ask how it went about two hours after you log medication. \"Still going?\" checks in every few hours while a record is open, so you can end it.")
            }
            if permission == .needsSettings {
                Section {
                    NotificationsOffNote(onOpenSettings: openSystemSettings)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .contentMargins(.bottom, Theme.Size.tabBar + Theme.Spacing.xl, for: .scrollContent)
        .background(Theme.background.ignoresSafeArea())
        .tint(Theme.accent)
        .navigationTitle("Reminders")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: dailyOn)
        .sensoryFeedback(.selection, trigger: followUpsOn)
        .sensoryFeedback(.selection, trigger: ongoingOn)
        .onAppear {
            dailyOn = model.reminders.dailyOn
            followUpsOn = model.reminders.followUpsOn
            ongoingOn = model.reminders.ongoingOn
            time = model.reminders.time
        }
        .task { permission = await Reminders.currentPermission() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { permission = await Reminders.currentPermission() } }
        }
        .onChange(of: dailyOn) { _, on in
            change(on, revert: { dailyOn = false }) { model.reminders.dailyOn = $0 }
        }
        .onChange(of: followUpsOn) { _, on in
            change(on, revert: { followUpsOn = false }) { model.reminders.followUpsOn = $0 }
        }
        .onChange(of: ongoingOn) { _, on in
            change(on, revert: { ongoingOn = false }) { model.reminders.ongoingOn = $0 }
        }
        .onChange(of: time) { _, value in model.reminders.setTime(value) }
        .onChange(of: model.reminders) { _, settings in
            Task { await Reminders.applyDaily(settings) }
        }
    }

    private func change(_ on: Bool, revert: @escaping () -> Void, apply: @escaping (Bool) -> Void) {
        guard on else {
            apply(false)
            return
        }
        Task {
            let result = await Reminders.requestPermission()
            permission = result == .denied ? .needsSettings : result
            if result == .granted {
                apply(true)
            } else {
                revert()
            }
        }
    }

    private func openSystemSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
    }
}
