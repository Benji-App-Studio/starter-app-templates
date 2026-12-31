import SwiftUI

/// The streak after Finish: a big flame burns up from its foot while the day count goes up and
/// this week's dots light in turn; under it a line on how the streak works.
struct FinishStreakPage: View {
    /// The workout just finished; the count starts from the streak without it.
    let workout: Workout
    let workouts: [Workout]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var lit = false

    var body: some View {
        let streak = ProgressMath.streakDays(workouts)
        let before = ProgressMath.streakDays(workouts.filter { $0 !== workout })
        FilledPage {
            RackStack(alignment: .center, spacing: Theme.Spacing.xl, from: 0) {
                VStack(spacing: Theme.Spacing.xs) {
                    Image("flame")
                        .resizable()
                        .scaledToFit()
                        .frame(width: Theme.Size.streakFlame, height: Theme.Size.streakFlame)
                        .mask { FlameLine(height: lit || reduceMotion ? 1 : 0) }
                        .background { RayBurst(tint: Theme.gold) }
                    Text(lit ? streak : before, format: .number)
                        .font(Theme.Typeface.numeral)
                        .foregroundStyle(Theme.onHero)
                        .contentTransition(.numericText(countsDown: false))
                    Text(streak == 1 ? "day streak!" : "day streak")
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.onHero)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(Formats.count(streak, "day", "days")) streak")
                .accessibilityAddTraits(.isHeader)

                VStack(spacing: Theme.Spacing.md) {
                    ProfileDayStrip(days: ProgressMath.lastSevenDays(workouts), tint: Theme.gold, isLit: lit)
                    Text(line(streak))
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(Theme.Spacing.md)
                .cardBackground()
            }
        }
        .task {
            try? await Task.sleep(for: Motion.beforeMoment)
            withAnimation(Motion.reduced(Motion.ignite, reduceMotion: reduceMotion)) { lit = true }
        }
    }

    private func line(_ streak: Int) -> String {
        if streak <= 1 {
            return "Off to a good start. Keep showing up to build that streak."
        }
        return "Rest days count too. Take up to \(ProgressMath.allowedRest) in a row and the streak holds."
    }
}
