import SwiftUI

/// The streak after Finish: the day count beside a big flame, this week's dots in a card, and a line
/// on how the streak works.
struct FinishStreakPage: View {
    let workouts: [Workout]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var lit = false

    var body: some View {
        let streak = ProgressMath.streakDays(workouts)
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                VStack(spacing: Theme.Spacing.xs) {
                    HStack(alignment: .center, spacing: Theme.Spacing.xs) {
                        Text("\(streak)")
                            .font(Theme.Typeface.numeral)
                            .foregroundStyle(Theme.onHero)
                            .contentTransition(.numericText())
                        Image("flame")
                            .resizable()
                            .scaledToFit()
                            .frame(width: Theme.Size.streakFlame, height: Theme.Size.streakFlame)
                            .scaleEffect(lit || reduceMotion ? 1 : 0.4)
                            .accessibilityHidden(true)
                    }
                    Text(streak == 1 ? "day streak!" : "day streak")
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.onHero)
                }
                .padding(.top, Theme.Spacing.section * 2)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(Formats.count(streak, "day", "days")) streak")
                .accessibilityAddTraits(.isHeader)

                VStack(spacing: Theme.Spacing.md) {
                    ProfileDayStrip(days: ProgressMath.lastSevenDays(workouts), tint: Theme.gold)
                    Text(line(streak))
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(Theme.Spacing.md)
                .cardBackground()
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.lg)
        }
        .scrollIndicators(.hidden)
        .onAppear {
            withAnimation(reduceMotion ? Motion.quick : Motion.reveal) { lit = true }
        }
    }

    private func line(_ streak: Int) -> String {
        if streak <= 1 {
            return "Off to a good start. Keep showing up to build that streak."
        }
        return "Rest days count too. Take up to \(ProgressMath.allowedRest) in a row and the streak holds."
    }
}
