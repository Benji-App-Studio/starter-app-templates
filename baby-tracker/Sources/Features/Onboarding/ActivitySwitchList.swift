import SwiftUI

/// Edge-to-edge white rows with the activity's art, a serif name and a switch, one hairline between each.
struct ActivitySwitchList: View {
    let activities: [TrackedActivity]
    @Binding var picks: Set<TrackedActivity>

    var body: some View {
        VStack(spacing: 0) {
            ForEach(activities) { activity in
                HStack(spacing: Theme.Spacing.md) {
                    ArtIcon(name: activity.icon, size: 40)
                    Toggle(isOn: $picks[contains: activity]) {
                        Text(activity.title)
                            .font(Theme.Typeface.rowLabel)
                            .foregroundStyle(Theme.ink)
                    }
                    .tint(Theme.accent)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.xs)
                .frame(minHeight: 70)
                Rectangle().fill(Theme.hairline).frame(height: 1)
            }
        }
        .background(Theme.surface)
        .overlay(alignment: .top) { Rectangle().fill(Theme.hairline).frame(height: 1) }
        .padding(.horizontal, -Theme.Spacing.gutter)
        .sensoryFeedback(.selection, trigger: picks)
    }
}
