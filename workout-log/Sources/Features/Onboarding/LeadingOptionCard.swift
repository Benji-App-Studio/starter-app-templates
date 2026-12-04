import SwiftUI

/// `OptionCard`'s look with a drawn leading view (level bars, a body map, an equipment tile)
/// instead of a symbol. Selected = mint border, label and tint; multi select shows round checks.
struct LeadingOptionCard<Leading: View>: View {
    let title: String
    var detail: String?
    let isSelected: Bool
    var showsCheck = false
    let action: () -> Void
    @ViewBuilder let leading: Leading

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                leading
                    .accessibilityHidden(true)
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
