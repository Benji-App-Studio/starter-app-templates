import SwiftUI

/// "Today", the date, and how many reminders are set (a tap opens Settings). At accessibility text
/// sizes the reminder capsule moves under the title instead of squeezing it.
struct TodayHeader: View {
    let settings: HydrationSettings
    let onShowReminders: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.scenePhase) private var scenePhase
    @State private var access: NotificationAccess?

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xs))
            : AnyLayout(HStackLayout(alignment: .top, spacing: Theme.Spacing.sm))
        layout {
            ScreenTitle(title: "Today", subtitle: Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)))
            if !dynamicTypeSize.isAccessibilitySize {
                Spacer(minLength: Theme.Spacing.xs)
            }
            ReminderChip(
                isOn: settings.remindersEnabled,
                isBlocked: access == .denied,
                count: settings.schedule.slots.count,
                action: onShowReminders
            )
        }
        .task(id: ReminderAccessKey(phase: scenePhase, enabled: settings.remindersEnabled)) {
            guard scenePhase == .active else { return }
            access = await Reminders.access()
        }
    }
}
