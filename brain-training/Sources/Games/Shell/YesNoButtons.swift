import SwiftUI

/// The two answer buttons for Swift Match and Ink Clash: No on the left, Yes on the right, always in
/// the same place.
struct YesNoButtons: View {
    var isEnabled = true
    let onAnswer: (Bool) -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            button(title: "No", symbol: "xmark", fill: Theme.dangerFill, value: false)
            button(title: "Yes", symbol: "checkmark", fill: Theme.successFill, value: true)
        }
        .disabled(!isEnabled)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }

    private func button(title: String, symbol: String, fill: Color, value: Bool) -> some View {
        Button { onAnswer(value) } label: {
            Label(title, systemImage: symbol)
                .font(Theme.Typeface.title3)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Size.choiceButton)
                .background(fill, in: .rect(cornerRadius: Theme.Radius.row))
                .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .accessibilityIdentifier(value ? "answer-yes" : "answer-no")
    }
}
