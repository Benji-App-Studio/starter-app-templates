import SwiftUI

/// The avatar with its level and points (opens the profile), and Settings, on the sky.
struct SceneTopBar: View {
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    let snapshot: ProgressSnapshot

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: openProfile) {
                HStack(spacing: Theme.Spacing.xs) {
                    AvatarView(style: model.avatar, size: Theme.Size.tapTarget)
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Level \(GoalBook.level(in: snapshot, earned: model.seenGoals))")
                            .font(Theme.Typeface.small)
                            .foregroundStyle(Theme.ink)
                        Text("\(GoalBook.points(in: snapshot, earned: model.seenGoals).formatted()) points")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                            .monospacedDigit()
                    }
                }
                .padding(.leading, Theme.Spacing.xxs)
                .padding(.trailing, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.xxs)
                .background(Theme.onSky, in: .capsule)
                .contentShape(.capsule)
            }
            .buttonStyle(PressStyle())
            .accessibilityElement(children: .combine)
            .accessibilityLabel("My profile")
            Spacer(minLength: Theme.Spacing.sm)
            IconButton(title: "Settings", systemImage: "gearshape", tint: Theme.ink, action: openSettings)
                .background(Theme.onSky, in: .circle)
        }
        // Lies on the picture, so it stops growing at the largest standard size.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .sensoryFeedback(.success, trigger: model.avatar)
    }

    private func openProfile() {
        model.showsAvatarTip = false
        router.open(.profile)
    }

    private func openSettings() {
        router.open(.settings)
    }
}
