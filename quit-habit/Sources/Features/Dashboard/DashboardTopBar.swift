import SwiftUI

/// The avatar with its level (opens the profile) and Settings, plus the one-time avatar tip.
struct DashboardTopBar: View {
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack {
                Button(action: openProfile) {
                    SnapshotReader(tick: .seconds(30)) { _, snapshot in
                        AvatarView(style: model.avatar, size: Theme.Size.avatar)
                            .overlay(alignment: .bottomTrailing) {
                                LevelBadge(level: GoalBook.level(in: snapshot, earned: model.seenGoals))
                            }
                    }
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("My profile")
                Spacer()
                IconButton(title: "Settings", systemImage: "gearshape", action: openSettings)
            }
            if model.showsAvatarTip {
                AvatarTipBubble(onClose: dismissTip)
                    .transition(.opacity)
            }
        }
        .animation(Motion.reduced(Motion.reveal, reduceMotion: reduceMotion), value: model.showsAvatarTip)
        .sensoryFeedback(.success, trigger: model.avatar)
    }

    private func openProfile() {
        model.showsAvatarTip = false
        router.open(.profile)
    }

    private func openSettings() {
        router.open(.settings)
    }

    private func dismissTip() {
        model.showsAvatarTip = false
    }
}
