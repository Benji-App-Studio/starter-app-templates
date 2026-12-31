import SwiftUI

/// Two samples of what a notification says, before the system asks.
struct NotificationsStep: View {
    /// The first baby's name from the step before, so the sample reads like their own phone.
    let babyName: String

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            NotificationPreview(title: "Breastfeeding timer is still running",
                                detail: "\(babyName.isEmpty ? "Your baby" : babyName)'s feed started 45 minutes ago. Tap to stop or adjust it.")
            NotificationPreview(title: "Next feed around 2:30 PM",
                                detail: "It's been about 3 hours since the last bottle.")
        }
    }
}
