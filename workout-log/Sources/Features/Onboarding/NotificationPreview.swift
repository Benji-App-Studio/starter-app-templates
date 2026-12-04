import SwiftUI

/// A mock lock-screen notification showing what a workout preview looks like, built from the
/// first routine of the starter plan.
struct NotificationPreview: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let routine = OnboardingExercises.firstRoutine(model.starterPlan)
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Image("kip-face")
                .resizable()
                .scaledToFit()
                .padding(Theme.Spacing.xxs)
                .frame(width: Theme.Size.headerAvatar, height: Theme.Size.headerAvatar)
                .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.table))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                HStack {
                    Text(AppConfig.name)
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.ink)
                    Spacer()
                    Text(OnboardingConfig.notificationTime)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                Text("\(OnboardingConfig.notificationTitle): \(routine.name)")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                Text(routine.exercises.prefix(3).map(\.name).joined(separator: ", "))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
        }
        .padding(Theme.Spacing.md)
        .cardBackground(radius: Theme.Radius.hero)
        .accessibilityElement(children: .combine)
    }
}
