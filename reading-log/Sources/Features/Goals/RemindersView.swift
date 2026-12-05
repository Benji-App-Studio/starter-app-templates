import SwiftUI

/// "Reminders": three slots, each with its own days and time. A switch turns a set slot on or
/// off; tapping a row edits it. If notifications are off for the app, a note says how to turn
/// them on.
struct RemindersView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @State private var editing: ReminderSlot?
    @State private var permission: Reminders.Permission = .notAsked

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("Have more flexibility! Set multiple reading reminders to better match your schedule.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                ForEach(model.reminders) { slot in
                    row(slot)
                }
                if permission == .denied {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Label("Notifications are off", systemImage: "bell.slash")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        Text("Reminders are saved, but iOS will not show them until notifications are allowed for \(AppConfig.name).")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                        Button("Open Settings") {
                            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                        }
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .frame(minHeight: Theme.Size.tapTarget)
                    }
                    .card(fill: Theme.goldSoft)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.sm)
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle("Reminders")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $editing) { slot in
            ReminderSheet(slot: slot) { saved in apply(saved) }
        }
        .task { permission = await Reminders.permission() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { permission = await Reminders.permission() } }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: model.reminders.map(\.isOn))
    }

    private func row(_ slot: ReminderSlot) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button {
                editing = slot
            } label: {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(slot.weekdays.isEmpty ? "Reminder \(slot.id + 1) not set" : "Reminder set")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    if !slot.weekdays.isEmpty {
                        Text("\(slot.daysText) at \(slot.timeText)")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                    } else {
                        Text("Tap to pick days and a time")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                    }
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget, alignment: .leading)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            Toggle("Reminder \(slot.id + 1)", isOn: Bindable(model).reminders[slot.id].isOn)
                .labelsHidden()
                .tint(Theme.accent)
                .disabled(slot.weekdays.isEmpty)
        }
        .card()
        .onChange(of: slot.isOn) { _, _ in sync() }
    }

    private func apply(_ slot: ReminderSlot) {
        model.reminders[slot.id] = slot
        sync()
    }

    private func sync() {
        Task {
            if model.reminders.contains(where: \.isSet), await Reminders.permission() == .notAsked {
                _ = await Reminders.requestPermission()
            }
            permission = await Reminders.permission()
            await Reminders.sync(model.reminders)
        }
    }
}
