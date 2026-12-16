import SwiftUI

/// One answer in a quiz sheet: the title on the left and a line icon on the right, on a pale
/// rounded row. The chosen one gets an accent outline.
struct QuizOption: View {
    let title: String
    let symbol: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Text(title)
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: Theme.Spacing.xs)
                Image(systemName: symbol)
                    .font(Theme.Typeface.title2.weight(.regular))
                    .foregroundStyle(isSelected ? Theme.accent : Theme.ink)
                    .frame(width: Theme.Size.symbolColumn + Theme.Spacing.xs)
            }
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.quizRow)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.option))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.option)
                    .strokeBorder(isSelected ? Theme.accent : .clear, lineWidth: Theme.Stroke.selected)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.option))
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
