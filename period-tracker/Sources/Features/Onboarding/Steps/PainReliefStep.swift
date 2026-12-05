import SwiftUI

/// Shown after "Yes" or "Not sure" to cramps: the guided routine that waits in Self Care, with its
/// three poses.
struct PainReliefStep: View {
    let onNext: () -> Void
    private let routine = RoutineLibrary.all[0]

    var body: some View {
        StepScaffold(primaryTitle: "Next", onPrimary: onNext) {
            VStack(spacing: Theme.Spacing.lg) {
                StepTitle(
                    title: "Period pain relief",
                    subtitle: "Guided routines help ease cramps in a few calm minutes."
                )
                ZStack(alignment: .bottomLeading) {
                    routine.color
                    Mascot(pose: .yoga, size: Theme.Size.heroArt)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(routine.title)
                            .font(Theme.Typeface.title3)
                            .foregroundStyle(Theme.ink)
                        Text("\(routine.minutes) minutes · \(routine.poses.count) poses")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }
                    .padding(Theme.Spacing.md)
                    .frame(maxWidth: 200, alignment: .leading)
                }
                .frame(height: 240)
                .clipShape(.rect(cornerRadius: Theme.Radius.card))
                VStack(spacing: Theme.Spacing.xs) {
                    ForEach(Array(routine.poses.enumerated()), id: \.element.id) { index, pose in
                        HStack(spacing: Theme.Spacing.sm) {
                            Text("\(index + 1)")
                                .font(Theme.Typeface.badge)
                                .foregroundStyle(Theme.onAccent)
                                .frame(width: 24, height: 24)
                                .background(Theme.accent, in: .circle)
                            Text(pose.name)
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.ink)
                            Spacer()
                        }
                        .padding(Theme.Spacing.sm)
                        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.small))
                    }
                }
            }
        }
    }
}
