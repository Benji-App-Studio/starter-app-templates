import SwiftUI

/// "330 ml / Hydration • 15% of your goal". Tapping switches to what is left. Once the goal is
/// met it says "Fresh Wednesday!".
struct AmountHeadline: View {
    let intake: DayIntake
    let unit: VolumeUnit
    @Binding var showsRemaining: Bool

    var body: some View {
        Button(action: toggle) {
            VStack(spacing: Theme.Spacing.xxs) {
                Text(title)
                    .font(intake.isComplete ? Theme.Typeface.title : Theme.Typeface.numeralHero)
                    .foregroundStyle(Theme.accent)
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(intake.hydrationMl)))
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Scale.hero)
                Text(subtitle)
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(Theme.secondary)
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
        if intake.isComplete { return "Fresh \(Date.now.formatted(.dateTime.weekday(.wide)))!" }
        return Volume.amount(showsRemaining ? intake.remainingMl : intake.hydrationMl, in: unit)
    }

    private var subtitle: String {
        if intake.isComplete {
            return "\(Volume.amount(intake.hydrationMl, in: unit)) hydration • \(intake.percent)% of your goal"
        }
        return showsRemaining
            ? "Remaining • \(100 - min(100, intake.percent))% of your goal"
            : "Hydration • \(intake.percent)% of your goal"
    }

    private func toggle() {
        guard !intake.isComplete else { return }
        showsRemaining.toggle()
    }
}
