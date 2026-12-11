import SwiftUI

/// One plan on "Choose your plan": a check, the name with its badge and trial, and the price per
/// week on the right, as in the reference.
struct PlanRow: View {
    let plan: Plan
    let isSelected: Bool
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    /// At accessibility sizes the price drops under the name instead of squeezing it.
    private var rowLayout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.sm))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.md))
    }

    private var detail: String {
        if plan.hasTrial { return "\(plan.trialDays) days free trial" }
        return plan.days == 365 ? "\(plan.displayPrice) / year" : "\(plan.displayPrice) / week"
    }

    private var perWeek: String {
        let weekly = plan.days == 7 ? plan.price : plan.price / Decimal(plan.days) * 7
        let text = weekly.formatted(.currency(code: plan.currencyCode).precision(.fractionLength(2)))
        return plan.hasTrial ? "then \(text) / week" : "\(text) / week"
    }

    var body: some View {
        Button(action: action) {
            rowLayout {
                CheckMark(isOn: isSelected)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    HStack(spacing: Theme.Spacing.xs) {
                        Text(plan.title)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        if let badge = plan.badge, !plan.hasTrial {
                            Text(badge)
                                .font(Theme.Typeface.badge)
                                .foregroundStyle(Theme.ink)
                                .padding(.horizontal, Theme.Spacing.xs)
                                .padding(.vertical, 2)
                                .background(Theme.magenta, in: .capsule)
                        }
                    }
                    Text(detail)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if !typeSize.isAccessibilitySize {
                    Spacer(minLength: Theme.Spacing.xs)
                }
                Text(perWeek)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget * 1.6, alignment: .leading)
            .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: Theme.Stroke.selected)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
            .motion(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("plan-\(plan.id.rawValue)")
    }
}
