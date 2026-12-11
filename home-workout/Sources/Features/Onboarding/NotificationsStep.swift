import SwiftUI

/// Step 8: asks for notification permission from Rally's own screen first, so the system prompt
/// never comes cold.
struct NotificationsStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        StepScroll {
            PartnerArt(partner: model.partner, pose: "cheer")
                .frame(height: 240)
                .frame(maxWidth: .infinity)
            StepTitle(title: "Stay on track", subtitle: "A short nudge makes the habit easier to keep. Turn reminders on and \(model.partner.name) will nudge you at \(ReminderClock.label(model.reminderMinutes)) on your workout days.")
        }
    }
}
