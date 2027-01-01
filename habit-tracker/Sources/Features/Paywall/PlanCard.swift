import SwiftUI

/// One plan: its name, its free days, its price, and what that is a week.
struct PlanCard: View {
    let plan: Plan
    let isSelected: Bool
    let select: () -> Void

    var body: some View {
        Button(action: select) {
            HStack(spacing: Theme.Spacing.sm) {
                ZStack {
                    Circle().strokeBorder(isSelected ? Theme.accent : Theme.ghost, lineWidth: 2)
                    Circle().fill(Theme.accent).padding(5).scaleEffect(isSelected ? 1 : 0.01)
                }
                .frame(width: 24, height: 24)
                .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 1) {
                    Text(plan.title)
                        .font(Theme.Typeface.name)
                        .foregroundStyle(Theme.ink)
                    if let days = plan.trialDays {
                        Text("\(days) days free")
                            .font(Theme.Typeface.captionStrong)
                            .foregroundStyle(Theme.accent)
                    }
                }
                Spacer(minLength: Theme.Spacing.xs)
                VStack(alignment: .trailing, spacing: 1) {
                    Text("\(plan.displayPrice) a \(plan.period)")
                        .font(Theme.Typeface.name)
                        .foregroundStyle(Theme.ink)
                    if plan.id == .yearly {
                        Text("\(plan.displayPricePerWeek) a week")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }
                }
                .multilineTextAlignment(.trailing)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: 64)
            .background(Theme.paper, in: .rect(cornerRadius: Theme.Radius.card))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .strokeBorder(isSelected ? Theme.accent : .clear, lineWidth: Theme.Line.selection)
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .animation(Motion.quick, value: isSelected)
    }
}
