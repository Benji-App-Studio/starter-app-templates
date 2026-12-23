import SwiftUI

/// A routine tile: title, length and Posy in yoga pose, with a lock when it needs Pro.
struct RoutineCard: View {
    let routine: Routine
    let isLocked: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack {
                Label("\(routine.minutes) min", systemImage: "clock")
                    .font(Theme.Typeface.small.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, Theme.Spacing.xs)
                    .padding(.vertical, Theme.Spacing.xxs)
                    .background(Theme.surface.opacity(0.8), in: .capsule)
                Spacer()
                if isLocked {
                    Image(systemName: "lock.fill")
                        .font(.footnote)
                        .foregroundStyle(Theme.ink)
                        .frame(width: 28, height: 28)
                        .background(Theme.surface.opacity(0.8), in: .circle)
                }
            }
            Spacer(minLength: 0)
            Mascot(pose: .yoga, size: Theme.Size.smallArt)
                .frame(maxWidth: .infinity, alignment: .trailing)
            Text(routine.title)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.leading)
                .lineLimit(2)
        }
        .padding(Theme.Spacing.sm)
        .frame(width: Theme.Size.routineCard * 0.8, height: Theme.Size.routineCard)
        .background(routine.color, in: .rect(cornerRadius: Theme.Radius.row))
        // A fixed-size tile: past this size the title can't fit; VoiceOver reads it whole.
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(routine.title), \(routine.minutes) minutes")
        .accessibilityValue(isLocked ? "Needs Pro" : "")
        .accessibilityAddTraits(.isButton)
    }
}
