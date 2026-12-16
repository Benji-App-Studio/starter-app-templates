import SwiftUI

/// One plan card: name and billing on the left, the weekly price and a radio on the right, and the
/// savings badge sitting on the card's top edge. `filled` paints the chosen card in the accent,
/// as the all-plans sheet does.
struct PlanRow: View {
    let plan: Plan
    let savingsPercent: Int?
    /// What the same year costs on the weekly plan, struck through beside the real price.
    var compareAt: String?
    let isSelected: Bool
    var filled = false
    let action: () -> Void

    private var isFilled: Bool { filled && isSelected }
    private var ink: Color { isFilled ? Theme.onAccent : Theme.ink }
    private var secondary: Color { isFilled ? Theme.onAccentSecondary : Theme.secondary }

    var body: some View {
        Button(action: action) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Theme.Spacing.sm) {
                    names
                    Spacer(minLength: Theme.Spacing.xs)
                    price(alignment: .trailing)
                    radio
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    HStack(alignment: .top) { names; Spacer(minLength: Theme.Spacing.xs); radio }
                    price(alignment: .leading)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.md + 2)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(isFilled ? Theme.accent : Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .strokeBorder(isSelected && !filled ? Theme.accent : Theme.hairline,
                                  lineWidth: isSelected && !filled ? Theme.Stroke.selected : 1)
            }
            .overlay(alignment: .topLeading) { badge }
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    @ViewBuilder private var badge: some View {
        if let savingsPercent {
            Text("Save \(savingsPercent)%")
                .font(Theme.Typeface.badge)
                .foregroundStyle(isFilled ? Theme.accent : Theme.onAccent)
                .lineLimit(1)
                .fixedSize()
                .padding(.horizontal, Theme.Spacing.xs + 2)
                .padding(.vertical, 3)
                .background(isFilled ? Theme.onAccent : Theme.accent, in: .capsule)
                // It rides the card's edge; at accessibility sizes it would grow down over the name.
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .offset(x: Theme.Spacing.md, y: -11)
        }
    }

    private var names: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(plan.title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(ink)
            // One text run, so at large sizes it wraps between words instead of inside a price.
            billing
                .font(Theme.Typeface.caption)
                .foregroundStyle(secondary)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var billing: Text {
        let terms = plan.trialDays.map { "\($0) days free, then \(plan.displayPrice)" } ?? "\(plan.displayPrice) a \(plan.period)"
        guard let compareAt else { return Text(terms) }
        return Text("\(Text(compareAt).strikethrough()) \(terms)")
    }

    private func price(alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 0) {
            Text(plan.displayPricePerWeek)
                .font(Theme.Typeface.headline)
                .foregroundStyle(ink)
                .monospacedDigit()
            Text("per week")
                .font(Theme.Typeface.caption)
                .foregroundStyle(secondary)
        }
    }

    private var radio: some View {
        Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
            .font(.title2)
            .foregroundStyle(isFilled ? Theme.onAccent : (isSelected ? Theme.accent : Theme.muted.opacity(0.5)))
            .contentTransition(.symbolEffect(.replace))
            .accessibilityHidden(true)
    }
}
