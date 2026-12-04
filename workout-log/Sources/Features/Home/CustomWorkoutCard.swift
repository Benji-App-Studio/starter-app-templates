import SwiftUI

/// The routine the plan puts next, on a violet card: the split it belongs to, its name, the first
/// exercises and a start button. Without Pro the card carries a lock and the button opens the paywall.
struct CustomWorkoutCard: View {
    let routine: Routine
    let splitName: String
    let index: ExerciseIndex
    let isLocked: Bool
    let onStart: () -> Void
    let onUnlock: () -> Void

    var body: some View {
        let entries = routine.orderedEntries
        let shown = entries.prefix(Theme.Size.homeWorkoutLines)
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    HStack(spacing: Theme.Spacing.xs) {
                        Text(splitName)
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.onHeroMuted)
                            .lineLimit(1)
                        if isLocked {
                            Label("PRO", systemImage: "lock.fill")
                                .font(Theme.Typeface.badge)
                                .foregroundStyle(Theme.onAccent)
                                .padding(.horizontal, Theme.Spacing.xs)
                                .padding(.vertical, Theme.Spacing.hair)
                                .background(Theme.gold, in: .capsule)
                                .accessibilityLabel("Pro")
                        }
                    }
                    Text(routine.name)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.onHero)
                        .lineLimit(2)
                    VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                        ForEach(shown, id: \.persistentModelID) { entry in
                            Text("\(entry.targetSets) × \(index.name(entry.exerciseID))")
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.onHeroMuted)
                                .lineLimit(1)
                        }
                        if entries.count > shown.count {
                            Text("and \(Formats.count(entries.count - shown.count, "more exercise"))")
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.onHeroMuted)
                        }
                    }
                    .padding(.top, Theme.Spacing.xs)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Mascot(pose: .lift, size: Theme.Size.homeWorkoutMascot)
            }
            HStack(alignment: .center, spacing: Theme.Spacing.sm) {
                Text("\(Formats.count(routine.setCount, "set")) · \(Formats.duration(Double(routine.setCount) * Self.secondsPerSet))")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.onHeroMuted)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Fit.label)
                Spacer(minLength: Theme.Spacing.xs)
                PrimaryButton(
                    title: isLocked ? "Unlock" : "Start",
                    systemImage: isLocked ? "lock.fill" : "play.fill",
                    action: isLocked ? onUnlock : onStart
                )
                .fixedSize()
            }
        }
        .padding(Theme.Spacing.lg)
        .background(Theme.heroTop, in: .rect(cornerRadius: Theme.Radius.hero))
        .accessibilityElement(children: .contain)
    }

    /// A rough session length: a set and its rest take about two and a half minutes.
    private static let secondsPerSet: TimeInterval = 150
}
