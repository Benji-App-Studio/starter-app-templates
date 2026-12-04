import SwiftUI

/// One plan as a radio card: what you pay today in big numbers, what follows in small print, and
/// "Save x%" on the yearly plan. Picked = mint border, mint tint and a filled check.
struct PlanChoiceCard: View {
    let plan: Plan
    let isSelected: Bool
    /// "Save 77%", computed from the store's prices; nil hides the badge.
    let savingsPercent: Int?
    let action: () -> Void

    private var title: String {
        guard let days = plan.trialDays else { return plan.title }
        return "Free \(days)-day trial"
    }

    private var dueToday: String {
        guard plan.trialDays != nil else { return plan.displayPrice }
        return Decimal.zero.formatted(.currency(code: plan.currencyCode))
    }

    private var detail: String {
        let perWeek = plan.id == .yearly ? ", \(plan.displayPricePerWeek) a week" : ""
        let lead = plan.trialDays == nil ? "" : "Then "
        return "\(lead)\(plan.displayPrice) a \(plan.period)\(perWeek)"
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(title)
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(isSelected ? Theme.select : Theme.ink)
                    Text(dueToday)
                        .font(Theme.Typeface.numeralSmall)
                        .foregroundStyle(Theme.ink)
                    Text(detail)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .multilineTextAlignment(.leading)
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(Theme.Icon.large)
                    .foregroundStyle(isSelected ? Theme.select : Theme.hairline)
                    .contentTransition(.symbolEffect(.replace))
                    .accessibilityHidden(true)
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.optionRow)
            .background(isSelected ? Theme.selectTint : Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .strokeBorder(isSelected ? Theme.select : Theme.hairline,
                                  lineWidth: isSelected ? Theme.Size.selectBorder : Theme.Line.hairline)
            }
            .overlay(alignment: .topTrailing) {
                if let savingsPercent {
                    Text("Save \(savingsPercent)%".uppercased())
                        .font(Theme.Typeface.badge)
                        .foregroundStyle(Theme.onAccent)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .padding(.vertical, Theme.Spacing.xxs)
                        .background(Theme.select, in: .capsule)
                        .alignmentGuide(.top) { $0[VerticalAlignment.center] }
                        .padding(.trailing, Theme.Spacing.md)
                }
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(CardPressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityValue(savingsPercent.map { "Save \($0) percent" } ?? "")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
