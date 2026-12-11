import SwiftUI

/// Step 14: the plan from the answers, with the daily length to pick.
struct PlanStep: View {
    let goals: [Goal]
    let exercise: Exercise
    let dayTime: DayTime?
    let score: Int?
    @Binding var minutes: Int

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            StepText(lead: "Your plan", emphasis: "is ready")
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                row("target", "Goals", goals.isEmpty ? "Feel calmer" : goals.map(\.chip).joined(separator: ", "))
                row("lungs", "Start with", "\(exercise.name) · \(exercise.patternText)")
                if let dayTime { row(dayTime.symbol, "When", dayTime.title) }
                if let score { row("gauge.with.needle", "Breath Score", "\(score) to start") }
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("Minutes a day")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.Dusk.secondary)
                    HStack(spacing: Theme.Spacing.xs) {
                        ForEach(Catalog.durations, id: \.self) { value in
                            Button {
                                minutes = value
                            } label: {
                                Text("\(value)")
                                    .font(Theme.Typeface.headline.monospacedDigit())
                                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
                                    .foregroundStyle(minutes == value ? Theme.Dusk.onLight : Theme.Dusk.ink)
                                    .background(minutes == value ? Color.white : Theme.Dusk.card,
                                                in: .rect(cornerRadius: Theme.Radius.chip))
                            }
                            .buttonStyle(PressStyle())
                            .accessibilityLabel(Formats.minutes(value))
                            .accessibilityAddTraits(minutes == value ? .isSelected : [])
                        }
                    }
                }
            }
            .padding(Theme.Spacing.md)
            .background(Theme.Dusk.card, in: .rect(cornerRadius: Theme.Radius.card))
        }
        .animation(Motion.quick, value: minutes)
        .sensoryFeedback(.selection, trigger: minutes)
    }

    private func row(_ symbol: String, _ title: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
            Image(systemName: symbol)
                .frame(width: 24)
                .foregroundStyle(Theme.Dusk.coral)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Theme.Typeface.label).foregroundStyle(Theme.Dusk.secondary)
                Text(value).font(Theme.Typeface.headline).foregroundStyle(Theme.Dusk.ink)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
