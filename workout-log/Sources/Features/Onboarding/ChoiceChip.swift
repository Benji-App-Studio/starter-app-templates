import SwiftUI

/// A quick answer: a raised slab that turns amber-tinted with an amber edge when picked.
struct ChoiceChip: View {
    let title: String
    var detail: String?
    var isNumber = false
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(title)
                    .font(isNumber ? Theme.Typeface.numeralMedium : Theme.Typeface.heading)
                    .foregroundStyle(isSelected ? Theme.accent : Theme.ink)
                    .lineLimit(2)
                    .minimumScaleFactor(Theme.Fit.chip)
                if let detail {
                    Text(detail)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .lineLimit(2)
                }
            }
            .frame(maxWidth: .infinity, alignment: isNumber ? .center : .leading)
            .padding(Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.chip)
            .background(isSelected ? Theme.accentTint : Theme.surface, in: .rect(cornerRadius: Theme.Radius.table))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.table)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: Theme.Line.hairline)
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}
