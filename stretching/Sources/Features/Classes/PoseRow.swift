import SwiftUI

/// One pose in a class's list: Noa's drawing, the name, the area and the hold.
struct PoseRow: View {
    let pose: Pose
    let seconds: Int

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(pose.art)
                .resizable()
                .scaledToFit()
                .padding(Theme.Spacing.xxs)
                .frame(width: 60, height: 60)
                .background(Theme.accentSoft, in: .rect(cornerRadius: Theme.Radius.control))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(pose.name)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(pose.sided ? "\(pose.area.title) · each side" : pose.area.title)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            Spacer(minLength: Theme.Spacing.xs)
            Text(Duration.seconds(seconds).formatted(.time(pattern: .minuteSecond)))
                .font(Theme.Typeface.callout.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(Theme.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}
