import SwiftUI

/// A single routine as a small tinted card: an icon top right, the name and its minutes.
struct ActivityCard: View {
    let workout: Workout
    let isLocked: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                HStack {
                    Spacer()
                    Image(systemName: isLocked ? "lock.fill" : "leaf.fill")
                        .font(.footnote)
                        .foregroundStyle(workout.tint.ink)
                        .frame(width: 32, height: 32)
                        .background(Theme.surface, in: .circle)
                        .accessibilityHidden(true)
                }
                Spacer(minLength: 0)
                Text(workout.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                    .lineLimit(3)
                Label("\(workout.minutes) min", systemImage: "clock")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .padding(Theme.Spacing.sm)
            .frame(width: 140, height: 150, alignment: .topLeading)
            .background(workout.tint.color, in: .rect(cornerRadius: Theme.Radius.card))
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
        .accessibilityElement(children: .combine)
        .accessibilityValue(isLocked ? "PRO, locked" : "")
    }
}
