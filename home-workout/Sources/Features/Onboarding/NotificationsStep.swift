import SwiftUI

/// Step 8: asks for notification permission from Rally's own screen first, so the system prompt
/// never comes cold.
struct NotificationsStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        StepScroll {
            PartnerMotion(partner: model.partner, pose: "cheer", isPlaying: true)
                .artHeight(260)
                .frame(maxWidth: .infinity)
            StepTitle(title: "Want a nudge at \(ReminderClock.label(model.reminderMinutes))?",
                      subtitle: "A short reminder on your workout days makes the habit easier to keep. That is all \(model.partner.name) sends.")
        }
    }
}
