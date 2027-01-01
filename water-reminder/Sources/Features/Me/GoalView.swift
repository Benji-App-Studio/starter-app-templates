import SwiftUI

/// How large the glass is: worked out from four answers, or the person's own number.
struct GoalView: View {
    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings
    @Environment(\.dynamicTypeSize) private var textSize
    @State private var answers = GoalAnswers()
    @State private var isOwn = false

    private var goalMl: Int { settings.goalMl(answers: model.answers) }

    var body: some View {
        SheetPage(title: "Your glass") {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(Volume.value(goalMl, in: settings.unit).formatted())
                    .font(Theme.Typeface.amount)
                    .contentTransition(.numericText(value: Double(goalMl)))
                Text("\(settings.unit.symbol) a day").font(Theme.Typeface.number)
            }
            .foregroundStyle(Theme.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .animation(Motion.quick, value: goalMl)
            .accessibilityElement(children: .combine)
            Card(padding: Theme.Spacing.md, spacing: 0) {
                Toggle("Set the number myself", isOn: $isOwn)
                    .font(Theme.Typeface.strong)
                    .tint(Theme.accent)
                    .frame(minHeight: Theme.Size.row)
                if isOwn {
                    RowLine()
                    GoalStepper(goalMl: goalMl, unit: settings.unit) { settings.customGoalMl = $0 }
                }
            }
            .foregroundStyle(Theme.ink)
            if !isOwn { questions }
            Text("A rule of thumb for healthy adults: about \(settings.unit == .ml ? "33 ml for each kilogram" : "half an ounce for each pound"), more when you move or when it is hot. If a doctor told you how much to drink, use that number.")
                .font(Theme.Typeface.small)
                .foregroundStyle(Theme.secondary)
                .padding(.horizontal, Theme.Spacing.xxs)
        }
        .animation(Motion.quick, value: isOwn)
        .onAppear {
            answers = model.goalAnswers
            isOwn = settings.customGoalMl != nil
        }
        .onChange(of: isOwn) { _, own in settings.customGoalMl = own ? goalMl : nil }
        .onChange(of: answers) { model.goalAnswers = answers }
    }

    private var questions: some View {
        Card(padding: Theme.Spacing.md, spacing: 0) {
            choice("Who drinks", $answers.sex, Sex.allCases, \.title)
            RowLine()
            FormRow(title: "Weight") {
                HStack(spacing: Theme.Spacing.sm) {
                    Text("\(weight.wrappedValue) \(settings.weightUnit.rawValue)").foregroundStyle(Theme.secondary)
                    Stepper("Weight", value: weight, in: weightRange).labelsHidden()
                }
                .padding(.leading, textSize.isAccessibilitySize ? 12 : 0)
            }
            RowLine()
            choice("Movement", $answers.activity, Activity.allCases, \.short)
            RowLine()
            choice("Weather", $answers.weather, Weather.allCases, \.title)
        }
        .font(Theme.Typeface.strong)
        .foregroundStyle(Theme.ink)
    }

    private func choice<Value: Hashable & Identifiable>(_ title: String, _ value: Binding<Value?>, _ all: [Value], _ name: KeyPath<Value, String>) -> some View {
        FormRow(title: title) {
            Picker(title, selection: value) {
                ForEach(all) { Text($0[keyPath: name]).tag(Optional($0)) }
            }
            .rowMenu()
            .tint(Theme.accent)
        }
    }

    private var weight: Binding<Int> { settings.weightUnit == .kg ? $answers.kilograms : $answers.pounds }
    private var weightRange: ClosedRange<Int> { GoalMath.weightRange(in: settings.weightUnit) }
}

/// Less, the number, more.
struct GoalStepper: View {
    let goalMl: Int
    let unit: VolumeUnit
    let onChange: (Int) -> Void

    var body: some View {
        HStack {
            button("minus", "Less", -1)
            Spacer()
            Text(Volume.amount(goalMl, in: unit))
                .font(Theme.Typeface.number)
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText(value: Double(goalMl)))
            Spacer()
            button("plus", "More", 1)
        }
        .padding(.vertical, Theme.Spacing.xs)
        .animation(Motion.quick, value: goalMl)
        .accessibilityElement()
        .accessibilityLabel("Goal for a day")
        .accessibilityValue(Volume.amount(goalMl, in: unit))
        .accessibilityAdjustableAction { change($0 == .increment ? 1 : -1) }
    }

    private func button(_ symbol: String, _ name: String, _ by: Int) -> some View {
        Button { change(by) } label: {
            Image(systemName: symbol)
                .font(.title3.weight(.bold))
                .foregroundStyle(Theme.accent)
                .frame(width: 52, height: 52)
                .background(Theme.well, in: .circle)
        }
        .buttonStyle(SinkStyle())
        .buttonRepeatBehavior(.enabled)
        .accessibilityLabel(name)
    }

    /// Steps land on round numbers: 50 ml or 2 oz.
    private func change(_ by: Int) {
        let step = unit == .ml ? 50 : 2
        let now = Volume.value(goalMl, in: unit)
        let next = by > 0 ? (now / step + 1) * step : ((now + step - 1) / step - 1) * step
        onChange(GoalMath.clamp(Volume.ml(from: Double(next), in: unit)))
    }
}
