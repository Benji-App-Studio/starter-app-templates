import SwiftUI

/// A card of switches, one per activity with its drawing. Used in onboarding and in Edit activities.
struct ActivitySwitches: View {
    let activities: [TrackedActivity]
    @Binding var picks: Set<TrackedActivity>

    var body: some View {
        FormGroup {
            ForEach(activities) { activity in
                Toggle(isOn: $picks[contains: activity]) {
                    HStack(spacing: Theme.Spacing.sm) {
                        KindBadge(kind: activity.kind)
                        Text(activity.title)
                            .font(Theme.Typeface.rowLabel)
                            .foregroundStyle(Theme.ink)
                    }
                }
                .tint(Theme.accent)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.xs)
                .frame(minHeight: Theme.Size.row)
            }
        }
        .sensoryFeedback(.selection, trigger: picks)
    }
}
