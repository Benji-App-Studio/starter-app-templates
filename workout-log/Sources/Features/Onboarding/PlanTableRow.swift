import SwiftUI

/// A row of the plan preview, drawn like a set: number, label, value, and a check that fills amber.
struct PlanTableRow: View {
    let line: PlanLine

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Text(line.id, format: .number)
                .font(Theme.Typeface.numeralSmall)
                .foregroundStyle(line.isSet ? Theme.accent : Theme.muted)
                .frame(width: Theme.Size.iconCell)
            Text(line.label)
                .font(Theme.Typeface.column)
                .foregroundStyle(Theme.muted)
                .frame(width: Theme.Size.planLabel, alignment: .leading)
                .lineLimit(1)
            Text(line.value ?? "–")
                .font(Theme.Typeface.label)
                .foregroundStyle(line.value == nil ? Theme.muted : Theme.ink)
                .lineLimit(1)
                .truncationMode(.tail)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentTransition(.opacity)
            Image(systemName: "checkmark")
                .font(.caption.weight(.bold))
                .foregroundStyle(line.isSet ? Theme.onAccent : Theme.muted)
                .frame(width: Theme.Size.iconCell, height: Theme.Size.iconCell)
                .background(line.isSet ? Theme.accent : Theme.raised, in: .rect(cornerRadius: Theme.Radius.small))
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.planRow)
        .background(line.isSet ? Theme.accentTint : .clear)
        .accessibilityElement(children: .combine)
        .accessibilityValue(line.isSet ? "Set" : "Not set yet")
    }
}
