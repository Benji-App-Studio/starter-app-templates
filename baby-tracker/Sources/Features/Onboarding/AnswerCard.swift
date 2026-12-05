import SwiftUI

/// A large single-choice answer with art, a title and a detail line. Selected cards get an accent ring and a check.
struct AnswerCard: View {
    let title: String
    let detail: String
    let icon: String
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                ArtIcon(name: icon, size: 52)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Theme.Typeface.cardTitle).foregroundStyle(Theme.ink)
                    Text(detail).font(Theme.Typeface.callout).foregroundStyle(Theme.secondary)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(isOn ? Theme.accent : Theme.hairline)
                    .contentTransition(.symbolEffect(.replace))
            }
            .padding(Theme.Spacing.md)
            .background(isOn ? Theme.accent.opacity(0.1) : Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .strokeBorder(isOn ? Theme.accent : Theme.hairline, lineWidth: isOn ? 2 : 1)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isOn)
        .accessibilityAddTraits(isOn ? [.isSelected, .isButton] : .isButton)
    }
}
