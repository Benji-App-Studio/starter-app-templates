import SwiftUI

/// The typed number, large, with the currency or unit beside it and a danger outline while it is out
/// of range.
struct AmountField: View {
    @Environment(AppModel.self) private var model
    let amount: HabitAmount
    @Binding var text: String
    let problem: String?
    let help: String
    var isFocused: FocusState<Bool>.Binding
    let onSubmit: () -> Void

    private var unit: String {
        let profile = model.profile
        switch amount {
        case .units: return profile.habit.habit.unitMany
        case .cost: return profile.currency.rawValue
        }
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
            TextField(amount.title, text: $text)
                .keyboardType(amount.keyboard)
                .focused(isFocused)
                .submitLabel(.done)
                .onSubmit(onSubmit)
                .multilineTextAlignment(.trailing)
                .font(Theme.Typeface.title)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
                .accessibilityLabel("\(amount.title), \(unit)")
                .accessibilityHint(problem ?? help)
            Text(unit)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.secondary)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Scale.label)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.control)
                .strokeBorder(problem == nil ? Theme.hairline : Theme.danger, lineWidth: problem == nil ? Theme.Stroke.hairline : Theme.Stroke.selected)
        }
        .animation(Motion.quick, value: problem == nil)
    }
}
