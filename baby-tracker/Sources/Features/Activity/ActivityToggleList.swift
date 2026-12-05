import SwiftUI

/// Icon, name and switch for each activity. Shared by onboarding and Edit Activities.
struct ActivityToggleList: View {
    let activities: [TrackedActivity]
    @Binding var picks: Set<TrackedActivity>

    var body: some View {
        VStack(spacing: 0) {
            ForEach(activities) { activity in
                HStack(spacing: Theme.Spacing.sm) {
                    ArtIcon(name: activity.icon, size: 40)
                    Toggle(activity.title, isOn: $picks[contains: activity])
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .tint(Theme.accent)
                }
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: 60)
                if activity != activities.last {
                    Divider().overlay(Theme.hairline).padding(.leading, 68)
                }
            }
        }
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .sensoryFeedback(.selection, trigger: picks)
    }
}
