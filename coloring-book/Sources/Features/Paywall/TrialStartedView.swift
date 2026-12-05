import SwiftUI

/// After the purchase: when the trial starts, when the reminder comes and when billing begins,
/// with an offer to schedule that reminder as a local notification.
struct TrialStartedView: View {
    let days: Int
    let onClose: () -> Void

    @State private var isScheduling = false
    @State private var notice: Notice?
    @State private var reminded = 0

    private var reminderDay: Int { max(days - PaywallConfig.reminderLeadDays, 1) }

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            HStack {
                Spacer()
                CircleButton(systemImage: "xmark", label: "Close", action: onClose)
            }
            Spacer(minLength: 0)
            VStack(spacing: Theme.Spacing.sm) {
                Text("Your \(days)-day trial has started")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text("We can remind you \(PaywallConfig.reminderLeadDays) days before your trial ends. You will need to allow notifications to receive it.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
            }
            .multilineTextAlignment(.center)

            VStack(spacing: Theme.Spacing.sm) {
                TrialTimelineRow(when: "Today", what: "Trial starts")
                TrialTimelineRow(when: "\(reminderDay) Days", what: "Receive reminder")
                TrialTimelineRow(when: "\(days) Days", what: "Billing begins")
            }

            VStack(spacing: Theme.Spacing.xs) {
                PillButton(title: "Remind Me", isLoading: isScheduling, action: remind)
                Button("Maybe later", action: onClose)
                    .font(Theme.Typeface.headline)
                    .frame(minHeight: Theme.Size.tap)
            }
            Spacer(minLength: 0)
        }
        .padding(Theme.Spacing.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
        .noticeAlert($notice)
        .sensoryFeedback(.success, trigger: reminded)
        .onChange(of: notice) { old, new in
            // The "notifications are off" alert was read: carry on into the app.
            if old != nil, new == nil { onClose() }
        }
    }

    private func remind() {
        isScheduling = true
        Task {
            let scheduled = await ReminderScheduler.scheduleTrialReminder(inDays: reminderDay)
            isScheduling = false
            if scheduled {
                reminded += 1
                onClose()
            } else {
                notice = Notice(title: "Notifications are off", message: "Turn them on for \(AppConfig.name) in Settings if you want the reminder.")
            }
        }
    }
}
