import SwiftUI

/// "How strong is your craving?" 1 to 5, with the word for the value.
struct StrengthSlider: View {
    let question: String
    @Binding var value: Int
    var tint = Theme.accent
    @State private var position: Double

    init(question: String, value: Binding<Int>, tint: Color = Theme.accent) {
        self.question = question
        _value = value
        self.tint = tint
        _position = State(initialValue: Double(value.wrappedValue))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            FlowQuestion(text: question)
            Text(Strength.title(value))
                .font(Theme.Typeface.heading)
                .foregroundStyle(tint)
                .contentTransition(.opacity)
            Slider(value: $position, in: Double(Strength.range.lowerBound)...Double(Strength.range.upperBound), step: 1) {
                Text(question)
            } minimumValueLabel: {
                Text("\(Strength.range.lowerBound)").font(Theme.Typeface.small)
            } maximumValueLabel: {
                Text("\(Strength.range.upperBound)").font(Theme.Typeface.small)
            }
            .tint(tint)
            .accessibilityValue(Strength.title(value))
        }
        .onChange(of: position) { value = Int(position.rounded()) }
        .sensoryFeedback(.selection, trigger: value)
    }
}
