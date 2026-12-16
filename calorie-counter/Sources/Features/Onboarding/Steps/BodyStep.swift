import SwiftUI

/// Age, height and weight as one stacked form that grows a field at a time, each with its unit toggle.
/// Everything is stored metric; `units` remembers the person's choice for display.
struct BodyStep: View {
    let context: QuizContext
    @State private var stage = 0
    @State private var age = ""
    @State private var heightCm = ""
    @State private var feet = ""
    @State private var inches = ""
    @State private var weight = ""
    @State private var imperial = 0
    @FocusState private var ageFocus: Bool
    @FocusState private var heightFocus: Bool
    @FocusState private var inchFocus: Bool
    @FocusState private var weightFocus: Bool

    private var section: QuizSection { context.step.section ?? .profile }

    var body: some View {
        QuizPage(section: context.step.section, progress: context.progress, anchorsToBottom: true) {
            group("How old are you?") {
                MeasureField(label: "Age", text: $age, unit: "years", isAnswered: stage > 0, section: section,
                             focus: $ageFocus, keyboard: .numberPad)
            }
            if stage >= 1 {
                group("What is your height?") {
                    if imperial == 1 {
                        HStack(spacing: Theme.Spacing.xs) {
                            MeasureField(label: "Feet", text: $feet, unit: "ft", isAnswered: stage > 1, section: section,
                                         focus: $heightFocus, keyboard: .numberPad, onUnit: switchUnits)
                            MeasureField(label: "Inches", text: $inches, unit: "in", isAnswered: stage > 1, section: section,
                                         focus: $inchFocus, keyboard: .numberPad)
                        }
                    } else {
                        MeasureField(label: "Height", text: $heightCm, unit: "cm", isAnswered: stage > 1, section: section,
                                     focus: $heightFocus, keyboard: .numberPad, onUnit: switchUnits)
                    }
                }
                .padding(.top, Theme.Spacing.lg)
                .transition(.opacity)
            }
            if stage >= 2 {
                group("What is your current weight?") {
                    MeasureField(label: "Weight", text: $weight, unit: imperial == 1 ? "lb" : "kg", section: section,
                                 focus: $weightFocus, onUnit: switchUnits)
                }
                .padding(.top, Theme.Spacing.lg)
                .transition(.opacity)
            }
        } bar: {
            BottomActionBar(title: "Next", isEnabled: isValid, onBack: back, onPrimary: next, docked: typing)
        }
        .animation(Motion.step, value: stage)
        .onAppear(perform: load)
    }

    private var typing: Bool { ageFocus || heightFocus || inchFocus || weightFocus }

    /// A question and its field, close together; the groups themselves sit further apart.
    private func group(_ title: String, @ViewBuilder field: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(title)
                .font(Theme.Typeface.lead)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            field()
        }
    }

    /// Converts what is typed so far, so switching units never loses an answer.
    private func switchUnits() {
        if imperial == 0 {
            if let cm = Double(heightCm) {
                let total = Int((cm / 2.54).rounded())
                feet = String(total / 12)
                inches = String(total % 12)
            }
            if let kg = Double(weight.replacingOccurrences(of: ",", with: ".")) {
                weight = String(Int((kg * Units.poundsPerKilo).rounded()))
            }
            imperial = 1
        } else {
            let totalInches = (Double(feet) ?? 0) * 12 + (Double(inches) ?? 0)
            if totalInches > 0 { heightCm = String(Int((totalInches * 2.54).rounded())) }
            if let lb = Double(weight.replacingOccurrences(of: ",", with: ".")) {
                weight = (lb / Units.poundsPerKilo).formatted(.number.precision(.fractionLength(0...1)))
            }
            imperial = 0
        }
    }

    private var ageValue: Int? { Int(age).flatMap { (13...100).contains($0) ? $0 : nil } }
    private var heightValue: Double? {
        let cm = imperial == 1
            ? ((Double(feet) ?? 0) * 12 + (Double(inches.replacingOccurrences(of: ",", with: ".")) ?? 0)) * 2.54
            : Double(heightCm.replacingOccurrences(of: ",", with: ".")) ?? 0
        return (100...250).contains(cm) ? cm : nil
    }
    private var weightValue: Double? {
        guard let raw = Double(weight.replacingOccurrences(of: ",", with: ".")) else { return nil }
        let kg = imperial == 1 ? raw / Units.poundsPerKilo : raw
        return (30...300).contains(kg) ? kg : nil
    }

    private var isValid: Bool {
        switch stage {
        case 0: ageValue != nil
        case 1: heightValue != nil
        default: weightValue != nil
        }
    }

    private func next() {
        switch stage {
        case 0: stage = 1; heightFocus = true
        case 1: stage = 2; weightFocus = true
        default:
            guard let ageValue, let heightValue, let weightValue else { return }
            var answers = context.values
            answers["age"] = String(ageValue)
            answers["height"] = String(heightValue)
            answers["weight"] = String(weightValue)
            answers["units"] = imperial == 1 ? "imperial" : "metric"
            context.answers.wrappedValue = answers
            context.next()
        }
    }

    private func back() {
        if stage > 0 { stage -= 1 } else { context.back?() }
    }

    private func load() {
        let answers = context.values
        imperial = answers.imperial ? 1 : 0
        if let value = answers.age { age = String(value) }
        if let cm = answers.heightCm {
            heightCm = String(Int(cm.rounded()))
            let total = Int((cm / 2.54).rounded())
            feet = String(total / 12)
            inches = String(total % 12)
        }
        if let kg = answers.weightKg {
            weight = imperial == 1 ? String(Int((kg * Units.poundsPerKilo).rounded())) : kg.formatted(.number.precision(.fractionLength(0...1)))
        }
        ageFocus = true
    }
}
