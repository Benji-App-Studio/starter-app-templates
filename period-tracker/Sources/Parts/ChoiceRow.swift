import SwiftUI

/// An answer: words, a line about it, and a mark when it is chosen.
struct ChoiceRow: View {
    let title: String
    var note: String?
    let isOn: Bool
    /// More than one answer can be chosen.
    var isMany = false
    var ground: Color = Theme.card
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
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: 60)
            .background(ground, in: .rect(cornerRadius: 20))
            .overlay { RoundedRectangle(cornerRadius: 20).strokeBorder(Theme.accentInk, lineWidth: 2).opacity(isOn ? 1 : 0) }
            .contentShape(.rect)
        }
        .buttonStyle(SinkStyle())
        .animation(Motion.quick, value: isOn)
        .sensoryFeedback(.selection, trigger: isOn)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

/// A short answer in a group that wraps.
struct ChoiceChip: View {
    let title: String
    var symbol: String?
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let symbol { Image(systemName: symbol).imageScale(.small).accessibilityHidden(true) }
                Text(title)
            }
            .font(Theme.Typeface.note.weight(.semibold))
            .foregroundStyle(isOn ? Theme.onAccent : Theme.ink)
            .padding(.horizontal, 14)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(minHeight: Theme.Size.hit)
            .background(isOn ? Theme.accent : Theme.well, in: .capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(SinkStyle())
        .animation(Motion.quick, value: isOn)
        .sensoryFeedback(.selection, trigger: isOn)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
