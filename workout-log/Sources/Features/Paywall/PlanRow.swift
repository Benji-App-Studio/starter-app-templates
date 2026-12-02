import SwiftUI

/// A plan drawn as a set-table row: the check fills amber like a done set when it is picked.
struct PlanRow: View {
    let plan: Plan
    let isSelected: Bool
    /// "Save 77%" on the yearly plan.
    let savingsPercent: Int?
    let action: () -> Void

    private var detail: String {
        plan.id == .yearly ? "\(plan.displayPricePerWeek) a week" : "Billed every week"
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: "checkmark")
                    .font(Theme.Icon.cell)
                    .foregroundStyle(isSelected ? Theme.onAccent : Theme.muted)
                    .frame(width: Theme.Size.iconCell, height: Theme.Size.iconCell)
                    .background(isSelected ? Theme.accent : Theme.raised, in: .rect(cornerRadius: Theme.Radius.small))
                    .accessibilityHidden(true)
                AdaptiveRow {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        HStack(spacing: Theme.Spacing.xs) {
                            Text(plan.title)
                                .font(Theme.Typeface.heading)
                                .foregroundStyle(Theme.ink)
                            if let savingsPercent {
                                Text("Save \(savingsPercent)%")
                                    .font(Theme.Typeface.badge)
                                    .foregroundStyle(Theme.onAccent)
                                    .padding(.horizontal, Theme.Spacing.xs)
                                    .padding(.vertical, Theme.Spacing.hair)
                                    .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.small))
                            }
                        }
                        Text(detail)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                            .lineLimit(2)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                } trailing: {
                    VStack(alignment: .trailing, spacing: Theme.Spacing.xxs) {
                        Text(plan.displayPrice)
                            .font(Theme.Typeface.numeralSmall)
                            .foregroundStyle(Theme.ink)
                        Text("per \(plan.period)")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }
                    .fixedSize()
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.row)
            .background(isSelected ? Theme.accentTint : .clear)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(plan.title), \(plan.displayPrice) per \(plan.period)")
        .accessibilityValue(savingsPercent.map { "Save \($0) percent" } ?? "")
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}
