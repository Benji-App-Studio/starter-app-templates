import SwiftUI

/// One plan on the paywall as a card: its name, the price, and how it is paid. The chosen one has a solid
/// edge and its tick wiped on. In a column, for large text, the same card is as wide as the page.
struct PlanTile: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let plan: Plan
    let savingsPercent: Int?
    let isSelected: Bool
    let action: () -> Void

    private var detail: String {
        switch plan.id {
        case .monthly: "each month"
        case .yearly: plan.displayPricePerMonth.map { "\($0) a month" } ?? "each year"
        case .lifetime: "paid once"
        }
    }

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: Theme.Spacing.xxs) {
                    Text(plan.title)
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Spacer(minLength: 0)
                    tick
                }
                Text(plan.displayPrice)
                    .font(Theme.Typeface.display)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(detail)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.vertical, Theme.Spacing.sm)
            .background(isSelected ? Theme.accentSoft : Theme.field, in: .rect(cornerRadius: Theme.Radius.row))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row).strokeBorder(Theme.accent, lineWidth: isSelected ? 2 : 0)
            }
            .overlay(alignment: .top) {
                if let savingsPercent {
                    Text("Save \(savingsPercent)%")
                        .font(Theme.Typeface.caption.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, Theme.Spacing.xs)
                        .padding(.vertical, 2)
                        .background(Theme.savings, in: .rect(cornerRadius: 7))
                        .fixedSize()
                        .offset(y: -12)
                }
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var tick: some View {
        Circle()
            .strokeBorder(Theme.muted, lineWidth: 1.5)
            .overlay {
                Circle()
                    .fill(Theme.accent)
                    .overlay {
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .heavy))
                            .foregroundStyle(Theme.onAccent)
                    }
                    .mask(alignment: .leading) { Rectangle().frame(width: isSelected ? 20 : 0) }
            }
            .frame(width: 20, height: 20)
            .accessibilityHidden(true)
    }
}
