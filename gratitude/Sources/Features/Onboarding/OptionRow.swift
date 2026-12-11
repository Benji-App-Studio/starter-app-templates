import SwiftUI

/// One answer in a choice step. Unselected: a quiet raised row with an empty ring.
/// Selected: an accent outline, a soft accent wash and a filled tick.
struct OptionRow: View {
    let title: String
    var art: String?
    var isSelected: Bool
    var isMulti = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                if let art {
                    ArtImage(art)
                        .frame(width: Theme.Size.spot, height: Theme.Size.spot)
                }
                Text(title)
                    .font(Theme.Typeface.body.weight(.medium))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                SelectionMark(isSelected: isSelected, isMulti: isMulti)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(minHeight: Theme.Size.optionRow)
            .background(isSelected ? Theme.accentSoft : Theme.raised, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? Theme.accent : .clear, lineWidth: 1.5)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.control))
        }
        .buttonStyle(PressStyle(scale: 0.98))
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
