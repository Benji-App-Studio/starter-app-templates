import SwiftUI

/// Age, height and weight on one card. Stored metric; `units` remembers what the person reads.
struct BodyPage: View {
    private enum Field: Hashable { case age, height, inches, weight }

    @Binding var answers: QuizAnswers
    @Binding var isTyping: Bool
    let onNext: () -> Void
    @State private var imperial: Bool
    @State private var age: String
    /// Centimetres or feet.
    @State private var height: String
    @State private var inches: String
    @State private var weight: String
    @State private var problem: String?
    @FocusState private var focus: Field?

    init(answers: Binding<QuizAnswers>, isTyping: Binding<Bool>, onNext: @escaping () -> Void) {
        _answers = answers
        _isTyping = isTyping
        self.onNext = onNext
        let saved = answers.wrappedValue
        let imperial = saved["units"] == nil ? Locale.current.measurementSystem == .us : saved.imperial
        _imperial = State(initialValue: imperial)
        _age = State(initialValue: saved.age.map(String.init) ?? "")
        let total = saved.heightCm.map { Int(($0 / 2.54).rounded()) }
        _height = State(initialValue: imperial ? total.map { String($0 / 12) } ?? "" : saved.heightCm.map(Units.number) ?? "")
        _inches = State(initialValue: total.map { String($0 % 12) } ?? "")
        _weight = State(initialValue: saved.weightKg.map { Units.number(imperial ? $0 * Units.poundsPerKilo : $0) } ?? "")
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                QuizTitle(title: "How big is your day?", detail: "Your age, height and weight say how much energy you use.")
                Picker("Units", selection: $imperial) {
                    Text("cm, kg").tag(false)
                    Text("ft, lb").tag(true)
                }
                .pickerStyle(.segmented)
                VStack(spacing: 0) {
                    NumberField(title: "Age", unit: "years", text: $age, field: Field.age, focus: $focus)
                    RowLine()
                    if imperial {
                        HStack(spacing: 0) {
                            NumberField(title: "Height", unit: "ft", text: $height, field: Field.height, focus: $focus)
                            NumberField(title: "", unit: "in", text: $inches, field: Field.inches, focus: $focus, spoken: "Height, in")
                                .frame(maxWidth: 120)
                        }
                    } else {
                        NumberField(title: "Height", unit: "cm", text: $height, field: Field.height, focus: $focus)
                    }
                    RowLine()
                    NumberField(title: "Weight", unit: imperial ? "lb" : "kg", text: $weight, field: Field.weight, focus: $focus, allowsDecimals: true)
                }
                .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card, style: .continuous))
                if let problem {
                    Text(problem)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.alert)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
        .footBar {
            Button("Next", action: next)
                .buttonStyle(.primary)
                .disabled(age.isEmpty && height.isEmpty && weight.isEmpty)
        }
        .onChange(of: focus) { _, field in isTyping = field != nil }
        .onChange(of: imperial) { old, new in convert(from: old, to: new) }
    }

    private func heightCm(imperial: Bool) -> Double? {
        guard let value = Units.parse(height) else { return nil }
        return imperial ? (value * 12 + (Units.parse(inches) ?? 0)) * 2.54 : value
    }

    private func weightKg(imperial: Bool) -> Double? {
        Units.parse(weight).map { imperial ? $0 / Units.poundsPerKilo : $0 }
    }

    /// Converts what is typed, so a change of units never loses an answer.
    private func convert(from old: Bool, to new: Bool) {
        let cm = heightCm(imperial: old), kg = weightKg(imperial: old)
        if let cm {
            let total = Int((cm / 2.54).rounded())
            height = new ? String(total / 12) : Units.number(cm.rounded())
            inches = new ? String(total % 12) : ""
        }
        if let kg { weight = Units.number(new ? (kg * Units.poundsPerKilo).rounded() : kg) }
    }

    /// Goes to the first empty field, says what is wrong, or saves.
    private func next() {
        problem = nil
        if age.isEmpty { return focus = .age }
        if height.isEmpty { return focus = .height }
        if weight.isEmpty { return focus = .weight }
        guard let years = Int(age), (13...100).contains(years) else {
            problem = "BiteCount is for people from 13 to 100 years."
            return focus = .age
        }
        guard let heightCm = heightCm(imperial: imperial), (120...230).contains(heightCm) else {
            problem = imperial ? "Type a height from 4 to 7 feet." : "Type a height from 120 to 230 cm."
            return focus = .height
        }
        guard let weightKg = weightKg(imperial: imperial), (30...300).contains(weightKg) else {
            problem = imperial ? "Type a weight from 66 to 660 lb." : "Type a weight from 30 to 300 kg."
            return focus = .weight
        }
        var saved = answers
        saved["age"] = String(years)
        saved["height"] = String(heightCm)
        saved["weight"] = String(weightKg)
        saved["units"] = imperial ? "imperial" : "metric"
        answers = saved
        focus = nil
        onNext()
    }
}
