import SwiftUI

/// "330 ml / Hydrated · 15% of today's goal". Tapping switches to what is left. Once the goal is
/// met it names the day.
struct AmountHeadline: View {
    let intake: DayIntake
    let unit: VolumeUnit
    @Binding var showsRemaining: Bool

    var body: some View {
        Button(action: toggle) {
            VStack(spacing: Theme.Spacing.xxs) {
                Text(title)
                    .font(intake.isComplete ? Theme.Typeface.title : Theme.Typeface.numeralHero)
                    .foregroundStyle(showsRemaining && !intake.isComplete ? Theme.ink : Theme.accent)
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(intake.hydrationMl)))
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Scale.hero)
                Text(subtitle)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.quietInk)
                    .contentTransition(.opacity)
            }
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .animation(Motion.quick, value: intake.hydrationMl)
        .animation(Motion.quick, value: showsRemaining)
        .accessibilityElement(children: .combine)
        .accessibilityHint(intake.isComplete ? "" : "Switches between drunk and remaining")
    }

    private var title: String {
        if intake.isComplete { return "\(Date.now.formatted(.dateTime.weekday(.wide))), well watered!" }
        return Volume.amount(showsRemaining ? intake.remainingMl : intake.hydrationMl, in: unit)
    }

    private var subtitle: String {
        if intake.isComplete {
            return "\(Volume.amount(intake.hydrationMl, in: unit)) hydrating · \(intake.percent)% of today's goal"
        }
        return showsRemaining
            ? "Left to drink · \(100 - min(100, intake.percent))% to go"
            : "Hydrated · \(intake.percent)% of today's goal"
    }

    private func toggle() {
        guard !intake.isComplete else { return }
        showsRemaining.toggle()
    }
}
