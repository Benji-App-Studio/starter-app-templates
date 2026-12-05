import SwiftUI

/// The notification warm-up: a mock reminder over a soft phone, then Next shows the iOS prompt.
/// Allowing it switches the period reminder on; either answer moves on.
struct NotificationStep: View {
    let onDone: () -> Void
    @Environment(AppModel.self) private var model
    @State private var isAsking = false

    var body: some View {
        StepScaffold(primaryTitle: "Next", primaryEnabled: !isAsking, onPrimary: ask) {
            VStack(spacing: Theme.Spacing.xl) {
                ZStack(alignment: .bottom) {
                    RoundedRectangle(cornerRadius: Theme.Radius.card)
                        .fill(LinearGradient(colors: [Theme.accentSoft, Theme.violetSoft], startPoint: .top, endPoint: .bottom))
                        .frame(height: 260)
                    VStack(spacing: Theme.Spacing.md) {
                        Mascot(pose: .bell, size: Theme.Size.smallArt * 1.6)
                        MockNotification(
                            title: AppConfig.name,
                            message: "Your period is expected to start in 2 days."
                        )
                    }
                    .padding(Theme.Spacing.md)
                }
                Text("Stay prepared with timely reminders and predictions you can trust.")
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private func ask() {
        isAsking = true
        Task {
            let permission = await Reminders.requestPermission()
            model.periodReminder = permission == .granted
            isAsking = false
            onDone()
        }
    }
}
