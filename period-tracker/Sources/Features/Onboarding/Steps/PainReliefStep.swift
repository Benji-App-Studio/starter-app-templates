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
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(routine.title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                    Text("\(routine.minutes) minutes · \(routine.poses.count) poses")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                    // Text and art share no space, so a long title or large text never runs into Posy.
                    HStack(alignment: .bottom) {
                        Image(systemName: "play.fill")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.accent)
                            .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                            .background(Theme.surface, in: .circle)
                            .accessibilityHidden(true)
                        Spacer(minLength: Theme.Spacing.sm)
                        Mascot(pose: .yoga, size: Theme.Size.stepArt)
                    }
                    .padding(.top, Theme.Spacing.xs)
                }
                .padding([.top, .horizontal], Theme.Spacing.lg)
                .padding(.bottom, Theme.Spacing.sm)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(routine.color, in: .rect(cornerRadius: Theme.Radius.card))
                VStack(spacing: Theme.Spacing.xs) {
                    ForEach(Array(routine.poses.enumerated()), id: \.element.id) { index, pose in
                        HStack(spacing: Theme.Spacing.sm) {
                            Text("\(index + 1)")
                                .font(Theme.Typeface.badge)
                                .foregroundStyle(Theme.onAccent)
                                .frame(width: Theme.Size.check, height: Theme.Size.check)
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
