import SwiftUI

/// One answer out of a few, on cards. A tap answers and goes on.
struct ChoiceList<Value: Hashable>: View {
    struct Choice: Identifiable {
        let value: Value
        let title: String
        var note: String?
        var symbol: String?
        var id: Value { value }
    }

    let choices: [Choice]
    let chosen: Value?
    let onChoose: (Value) -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            ForEach(Array(choices.enumerated()), id: \.element.id) { index, choice in
                Button { onChoose(choice.value) } label: { card(choice) }
                    .buttonStyle(SinkStyle())
                    .accessibilityAddTraits(choice.value == chosen ? .isSelected : [])
                    .rise(index)
            }
        }
    }

    private func card(_ choice: Choice) -> some View {
        let isChosen = choice.value == chosen
        return HStack(spacing: Theme.Spacing.md) {
            if let symbol = choice.symbol {
                Image(systemName: symbol)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                    .frame(width: 34)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(choice.title).font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                if let note = choice.note { Text(note).font(Theme.Typeface.small).foregroundStyle(Theme.secondary) }
            }
            .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
            Image(systemName: isChosen ? "checkmark.circle.fill" : "circle")
                .font(.title3)
                .foregroundStyle(isChosen ? Theme.accent : Theme.secondary.opacity(0.6))
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .frame(minHeight: 62)
        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.tile))
        .contentShape(.rect)
    }
}
