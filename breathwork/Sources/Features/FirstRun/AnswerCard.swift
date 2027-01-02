import SwiftUI

/// One answer: a card with its paper, or with a time.
struct AnswerCard: View {
    let title: String
    let detail: String?
    let paper: BellowsPaper?
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                if let paper { PaperSwatch(paper: paper, folds: 3).frame(width: 42, height: 32) }
                Text(title).font(Theme.Typeface.headline).multilineTextAlignment(.leading)
                Spacer(minLength: Theme.Spacing.xs)
                if let detail { Text(detail).font(Theme.Typeface.callout).foregroundStyle(Theme.secondary) }
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isOn ? Theme.accent : Theme.secondary.opacity(0.5))
                    .contentTransition(.symbolEffect(.replace))
            }
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isOn ? Theme.accent : Theme.hairline, lineWidth: isOn ? 2 : 1)
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle(scale: 0.98))
        .animation(Motion.quick, value: isOn)
        .sensoryFeedback(.selection, trigger: isOn)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }
}
