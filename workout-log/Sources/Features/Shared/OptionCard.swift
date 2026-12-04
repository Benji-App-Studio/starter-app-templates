import SwiftUI

/// One answer: a dark rounded card with an optional leading icon, a label, an optional trailing
/// hint and, for multi-select, a round check. Selected = mint border, mint label, mint tint.
struct OptionCard: View {
    let title: String
    var detail: String?
    var trailing: String?
    var symbol: String?
    var image: String?
    let isSelected: Bool
    var showsCheck = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                if let image {
                    Image(image)
                        .resizable()
                        .scaledToFit()
                        .frame(width: Theme.Size.optionIcon, height: Theme.Size.optionIcon)
                        .accessibilityHidden(true)
                } else if let symbol {
                    Image(systemName: symbol)
                        .font(Theme.Icon.row.weight(.semibold))
                        .foregroundStyle(isSelected ? Theme.select : Theme.muted)
                        .frame(width: Theme.Size.optionIcon, height: Theme.Size.optionIcon)
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                    Text(title)
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(isSelected ? Theme.select : Theme.ink)
                    if let detail {
                        Text(detail)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .multilineTextAlignment(.leading)
                if let trailing {
                    Text(trailing)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(isSelected ? Theme.select : Theme.muted)
                }
                if showsCheck {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(Theme.Icon.large)
                        .foregroundStyle(isSelected ? Theme.select : Theme.hairline)
                        .contentTransition(.symbolEffect(.replace))
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.optionRow)
            .background(isSelected ? Theme.selectTint : Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .strokeBorder(isSelected ? Theme.select : Theme.hairline,
                                  lineWidth: isSelected ? Theme.Size.selectBorder : Theme.Line.hairline)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(CardPressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
