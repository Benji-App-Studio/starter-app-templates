import SwiftUI

/// Every daily reminder, grouped like the reference (journal, affirmations, vision board, Daily Zen).
/// Changes reschedule at once; when notifications are off it says how to turn them on.
struct RemindersView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @State private var permission: NotificationPermission = .granted

    private let labels: [ReminderSlot.Kind: String] = [
        .journalMorning: "After waking up",
        .journalMidday: "Midday pause",
        .journalEvening: "Before sleeping",
        .affirmation: "Play my affirmations",
        .vision: "Look at my board",
        .zen: "Read Daily Zen",
    ]

    var body: some View {
        @Bindable var model = model
        Form {
            if permission == .needsSettings || permission == .denied {
                Section {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Label("Notifications are off", systemImage: "bell.slash")
                            .font(Theme.Typeface.headline)
                        Text("Reminders can't arrive until notifications are allowed for \(AppConfig.name).")
                            .font(Theme.Typeface.subheadline)
                            .foregroundStyle(Theme.secondary)
                        Button("Open Settings") {
                            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                        }
                        .font(Theme.Typeface.subheadline.weight(.semibold))
                        .frame(minHeight: Theme.Size.tapTarget)
                    }
                }
            }
            ForEach(sections, id: \.self) { section in
                Section(section) {
                    ForEach(ReminderSlot.Kind.allCases.filter { $0.section == section }, id: \.self) { kind in
                        let index = model.slotIndex(kind)
                        Toggle(isOn: $model.reminders[index].isOn) {
                            Label(labels[kind] ?? kind.message.title, systemImage: kind.symbol)
                        }
                        .tint(Theme.success)
                        if model.reminders[index].isOn {
                            DatePicker("Time", selection: $model.reminders[index].time, displayedComponents: .hourAndMinute)
                        }
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Backdrop())
        .navigationTitle("Reminders")
        .navigationBarTitleDisplayMode(.inline)
        .animation(Motion.quick, value: model.reminders)
        .sensoryFeedback(.selection, trigger: model.reminders.map(\.isOn))
        .task { permission = await Reminders.permission() }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            Task { permission = await Reminders.permission() }
        }
        .task(id: model.reminders) {
            if model.reminders.contains(where: \.isOn), permission == .notAsked {
                permission = await Reminders.requestPermission()
            }
            await Reminders.schedule(model.reminders)
        }
    }

    private var sections: [String] {
        ReminderSlot.Kind.allCases.map(\.section).reduce(into: []) { result, section in
            if !result.contains(section) { result.append(section) }
        }
    }
}
