import SwiftUI

/// One weekday as a chip: mint border and tint when picked, quiet on the raised track when not.
struct ReminderDayChip: View {
    let title: String
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.label)
                .foregroundStyle(isSelected ? Theme.select : Theme.muted)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Fit.label)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                .background(isSelected ? Theme.selectTint : Theme.raised, in: .rect(cornerRadius: Theme.Radius.table))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.table)
                        .strokeBorder(isSelected ? Theme.select : .clear, lineWidth: Theme.Size.selectBorder)
                }
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
