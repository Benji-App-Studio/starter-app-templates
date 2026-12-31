import SwiftUI

/// One pose of a class: Noa's drawing, the name, the area and the hold. A tap opens it: Noa moves in
/// the pose, with what to do and what it stretches.
struct PoseRow: View {
    let pose: Pose
    let seconds: Int
    let isOpen: Bool
    let onTap: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: Theme.Spacing.sm) {
                if typeSize.isAccessibilitySize {
                    // Large words get the whole width.
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        HStack {
                            picture
                            Spacer(minLength: 0)
                            arrow
                        }
                        words
                        time
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    HStack(spacing: Theme.Spacing.sm) {
                        picture
                        words
                        Spacer(minLength: Theme.Spacing.xs)
                        time
                        arrow
                    }
                }
                if isOpen {
                    VStack(spacing: Theme.Spacing.sm) {
                        PoseMotion(art: pose.art)
                            .frame(height: 210)
                            .frame(maxWidth: .infinity)
                            .background(Theme.accentSoft, in: .rect(cornerRadius: Theme.Radius.control))
                        Text(pose.cue)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text("Stretches: \(pose.muscles.joined(separator: ", ").lowercased())")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .transition(.asymmetric(insertion: .move(edge: .top).combined(with: .opacity), removal: .opacity))
                }
            }
            .padding(.vertical, Theme.Spacing.xs)
            .clipped()
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityValue(isOpen ? "Open" : "Closed")
    }

    private var picture: some View {
        Image(pose.art)
            .resizable()
            .scaledToFit()
            .padding(Theme.Spacing.xxs)
            .frame(width: 60, height: 60)
            .background(Theme.accentSoft, in: .rect(cornerRadius: Theme.Radius.control))
            .accessibilityHidden(true)
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(pose.name)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            Text(pose.sided ? "\(pose.area.title), each side" : pose.area.title)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
        }
        .multilineTextAlignment(.leading)
    }

    private var time: some View {
        Text(Duration.seconds(seconds).formatted(.time(pattern: .minuteSecond)))
            .font(Theme.Typeface.callout.weight(.semibold))
            .monospacedDigit()
            .foregroundStyle(Theme.secondary)
    }

    private var arrow: some View {
        Image(systemName: "chevron.down")
            .font(.caption.weight(.bold))
            .foregroundStyle(Theme.muted)
            .rotationEffect(.degrees(isOpen ? 180 : 0))
            .accessibilityHidden(true)
    }
}
