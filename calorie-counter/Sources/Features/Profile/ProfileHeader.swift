import SwiftUI

/// The mint top of Profile: Berry as the avatar, the name, the goal, the daily calories and Settings.
struct ProfileHeader: View {
    @Environment(AppModel.self) private var model
    let onSettings: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Art("berry-wave", height: 72).breathing()
                .frame(width: 72, height: 72)
                .background(Theme.surface, in: .circle)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(model.answers.name.isEmpty ? "Your profile" : model.answers.name)
                    .font(Theme.Typeface.displaySmall)
                    .foregroundStyle(Theme.ink)
                Text(model.answers.goal.label)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.body)
                if let email = model.answers.values["email"], !email.isEmpty {
                    Text(email)
                        .font(Theme.Typeface.footnote)
                        .foregroundStyle(Theme.muted)
                        .lineLimit(1)
                }
                Text("\(model.dailyTarget) Cal / d")
                    .font(Theme.Typeface.caption.weight(.bold))
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, Theme.Spacing.xxs)
                    .background(Theme.surface, in: .capsule)
            }
            Spacer()
            IconButton(title: "Settings", systemImage: "gearshape.fill", background: Theme.surface, action: onSettings)
                .font(.title3)
                .foregroundStyle(Theme.ink)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.md)
    }
}
