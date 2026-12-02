import SwiftUI

/// The one raised object in Settings: your dial at its focus length, the break as a small green dial
/// beside the words, and the day it adds up to; then the three values that set it, each with minus
/// and plus. The dial turns as the length changes. It is read-only here, so it never takes a scroll.
struct PlanCard: View {
    @Bindable var preferences: FocusPreferences

    private var focus: Int { preferences.focusMinutes }
    private var rest: Int { preferences.breakMinutes }
    private var goal: Int { preferences.dailyGoal }

    var body: some View {
        VStack(spacing: 0) {
            AdaptiveStack(rowSpacing: Theme.Spacing.md, columnSpacing: Theme.Spacing.md) {
                DialView(
                    minutes: Double(focus),
                    spokenLabel: "Your dial",
                    spokenValue: TimeFormat.spokenMinutes(focus)
                ) {
                    DialReading(number: "\(focus)", caption: "min", numericValue: Double(focus))
                }
                .frame(width: Theme.Size.planDial, height: Theme.Size.planDial)
                .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(TimeFormat.minutes(goal * focus))
                        .font(Theme.Typeface.numeral)
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Typeface.figureFit)
                        .numericTransition(Double(goal * focus))
                    Text(goal == 1 ? "of focus a day, in 1 session" : "of focus a day, in \(goal) sessions")
                        .font(Theme.Typeface.subheadline)
                        .foregroundStyle(Theme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Label {
                        Text("\(rest) min break after each")
                            .font(Theme.Typeface.subheadline)
                            .foregroundStyle(Theme.secondary)
                            .monospacedDigit()
                    } icon: {
                        MiniDial(minutes: rest, tint: Theme.breakTone, size: Theme.Size.slot)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Your plan")
                .accessibilityValue("\(TimeFormat.minutes(goal * focus)) a day: \(goal) sessions of \(focus) minutes, a \(rest) minute break after each")
            }
            .padding(.bottom, Theme.Spacing.md)

            Rule()
            PlanStepperRow(
                title: "Focus length",
                detail: "Where the dial starts",
                value: "\(focus) min",
                spokenValue: TimeFormat.spokenMinutes(focus),
                canDecrease: focus > FocusSettings.focusRange.lowerBound,
                canIncrease: focus < FocusSettings.focusRange.upperBound,
                onDecrease: { step(\.focusMinutes, by: -FocusSettings.focusStep, in: FocusSettings.focusRange) },
                onIncrease: { step(\.focusMinutes, by: FocusSettings.focusStep, in: FocusSettings.focusRange) }
            )
            Rule()
            PlanStepperRow(
                title: "Break length",
                value: "\(rest) min",
                spokenValue: TimeFormat.spokenMinutes(rest),
                canDecrease: rest > FocusSettings.breakRange.lowerBound,
                canIncrease: rest < FocusSettings.breakRange.upperBound,
                onDecrease: { step(\.breakMinutes, by: -FocusSettings.breakStep, in: FocusSettings.breakRange) },
                onIncrease: { step(\.breakMinutes, by: FocusSettings.breakStep, in: FocusSettings.breakRange) }
            )
            Rule()
            PlanStepperRow(
                title: "Daily goal",
                detail: "Sessions that make a full day",
                value: "\(goal)",
                spokenValue: goal == 1 ? "1 session" : "\(goal) sessions",
                canDecrease: goal > FocusSettings.goalRange.lowerBound,
                canIncrease: goal < FocusSettings.goalRange.upperBound,
                onDecrease: { step(\.dailyGoal, by: -1, in: FocusSettings.goalRange) },
                onIncrease: { step(\.dailyGoal, by: 1, in: FocusSettings.goalRange) }
            )
        }
        .padding(Theme.Spacing.md)
        .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.card))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.hairline)
        }
    }

    private func step(_ value: ReferenceWritableKeyPath<FocusPreferences, Int>, by amount: Int, in range: ClosedRange<Int>) {
        preferences[keyPath: value] = (preferences[keyPath: value] + amount).clamped(to: range)
    }
}
