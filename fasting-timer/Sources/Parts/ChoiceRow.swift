import SwiftUI

/// An answer: words, a line about it, and a mark when it is chosen.
struct ChoiceRow: View {
    let title: String
    var note: String?
    let isOn: Bool
    /// More than one answer can be chosen.
    var isMany = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                    if let note { Text(note).font(Theme.Typeface.note).foregroundStyle(Theme.secondary) }
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: isMany ? (isOn ? "checkmark.square.fill" : "square") : (isOn ? "checkmark.circle.fill" : "circle"))
                    .font(.title3)
                    .foregroundStyle(isOn ? Theme.accentInk : Theme.secondary)
                    .contentTransition(.symbolEffect(.replace))
            }
            .padding(Theme.Spacing.md)
            .frame(minHeight: 66)
            .background(Theme.card, in: .rect(cornerRadius: 22))
            .overlay { RoundedRectangle(cornerRadius: 22).strokeBorder(Theme.accentInk, lineWidth: 2).opacity(isOn ? 1 : 0) }
            .contentShape(.rect)
        }
        .buttonStyle(SinkStyle())
        .animation(Motion.quick, value: isOn)
        .sensoryFeedback(.selection, trigger: isOn)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
