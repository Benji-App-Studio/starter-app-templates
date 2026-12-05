import SwiftUI

/// One day of the programme: the picture, "Day 1 of 7", the routine's name, its areas and Start.
struct ProgramCard: View {
    let workout: Workout
    let dayLabel: String
    let isDone: Bool
    let isLocked: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                ArtImage(name: workout.art)
                    .frame(maxWidth: .infinity)
                    .frame(height: 230)
                    .padding(.top, Theme.Spacing.md)
                    .background(workout.tint.color)
                    .overlay(alignment: .topTrailing) {
                        if isLocked {
                            ProBadge().padding(Theme.Spacing.sm)
                        } else if isDone {
                            Label("Done", systemImage: "checkmark.circle.fill")
                                .font(Theme.Typeface.badge)
                                .foregroundStyle(Theme.sage)
                                .padding(.horizontal, Theme.Spacing.xs)
                                .padding(.vertical, Theme.Spacing.xxs)
                                .background(Theme.sageSoft, in: .capsule)
                                .padding(Theme.Spacing.sm)
                        }
                    }
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(dayLabel)
                        .font(Theme.Typeface.caption.weight(.semibold))
                        .foregroundStyle(Theme.muted)
                    Text(workout.title)
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.leading)
                    Text(workout.areas.map(\.title).joined(separator: " · "))
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    Label(isLocked ? "Unlock" : "Start", systemImage: isLocked ? "lock.fill" : "play.fill")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.onAccent)
                        .frame(maxWidth: .infinity)
                        .frame(height: Theme.Size.tapTarget + Theme.Spacing.xxs)
                        .background(Theme.accent, in: .capsule)
                        .padding(.top, Theme.Spacing.xs)
                }
                .padding(Theme.Spacing.md)
            }
            .background(Theme.surface)
            .clipShape(.rect(cornerRadius: Theme.Radius.card))
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(isLocked ? "Opens the plans" : "Opens the routine")
    }
}
