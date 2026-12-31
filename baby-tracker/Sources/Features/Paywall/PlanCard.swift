import SwiftUI

/// One plan on the plans screen. The chosen one gets the drawn ring.
struct PlanCard: View {
    let plan: Plan
    let savingsPercent: Int?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 2) {
                Text(plan.title)
                    .font(Theme.Typeface.rowLabel)
                Text("\(plan.displayPrice) / \(plan.period)")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .monospacedDigit()
                Text(plan.id == .yearly ? "\(plan.displayPricePerWeek) a week" : "Billed weekly")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            .foregroundStyle(Theme.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.75)
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay { ChoiceRing(shape: RoundedRectangle(cornerRadius: Theme.Radius.control), isOn: isSelected) }
            // Sits on the edge, so it never takes room from the name of the plan.
            .overlay(alignment: .topTrailing) {
                if let savingsPercent {
                    Text("Save \(savingsPercent)%")
                        .font(Theme.Typeface.micro.weight(.semibold))
                        .foregroundStyle(Theme.onApricot)
                        .padding(.horizontal, Theme.Spacing.xs)
                        .padding(.vertical, 3)
                        .background(Theme.apricot, in: .capsule)
                        .fixedSize()
                        .alignmentGuide(.top) { $0[VerticalAlignment.center] }
                        .padding(.trailing, Theme.Spacing.sm)
                }
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.control))
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
