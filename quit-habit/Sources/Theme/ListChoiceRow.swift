import SwiftUI

/// A plain single-choice row for long lists on a card (craving contexts), with a hairline under it; picked, the text turns bold in the flow's colour and a small ring appears at the right.
struct ListChoiceRow: View {
    /// The icon column grows with Dynamic Type so large symbols never run into the label.
    @ScaledMetric(relativeTo: .body) private var symbolWidth = Theme.Size.listSymbol
    let title: String
    var symbol: String?
    var tint = Theme.accentInk
    let isSelected: Bool
    var isLast = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 0) {
                HStack(spacing: Theme.Spacing.sm) {
                    if let symbol {
                        Image(systemName: symbol)
                            .font(.callout)
                            .foregroundStyle(isSelected ? tint : Theme.muted)
                            .frame(width: symbolWidth)
                            .accessibilityHidden(true)
                    }
                    Text(title)
                        .font(isSelected ? Theme.Typeface.optionSelected : Theme.Typeface.option)
                        .foregroundStyle(isSelected ? tint : Theme.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Circle()
                        .strokeBorder(tint, lineWidth: 2)
                        .frame(width: Theme.Size.listRing, height: Theme.Size.listRing)
                        .opacity(isSelected ? 1 : 0)
                        .scaleEffect(isSelected ? 1 : 0.4)
                        .accessibilityHidden(true)
                }
                .padding(.vertical, Theme.Spacing.sm)
                .frame(minHeight: Theme.Size.answerRow)
                if !isLast { Divider() }
            }
            .contentShape(.rect)
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
