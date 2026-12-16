import SwiftUI

/// One plan on the paywall, as a full-width row: a selection mark, the plan and how it is billed on
/// the left, the price a month on the right. Selected: white with a coral outline. The yearly plan
/// carries its free-trial badge on the top edge.
struct PlanCard: View {
    let plan: Plan
    let isSelected: Bool
    let action: () -> Void

    /// Half the trial badge's height, grown with Dynamic Type, so the card's content clears the
    /// badge that sits on its top edge.
    @ScaledMetric(relativeTo: .caption) private var badgeInset: CGFloat = 12

    var body: some View {
        Button(action: action) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Theme.Spacing.sm) {
                    mark
                    titles
                    Spacer(minLength: Theme.Spacing.xs)
                    price(alignment: .trailing)
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    HStack(spacing: Theme.Spacing.sm) {
                        mark
                        titles
                    }
                    price(alignment: .leading)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.top, plan.trialDays == nil ? Theme.Spacing.md : Theme.Spacing.sm + badgeInset)
            .padding(.bottom, Theme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: 76, alignment: .leading)
            .foregroundStyle(isSelected ? Theme.Dusk.onLight : Theme.Dusk.ink)
            .background(isSelected ? Color.white : Theme.Dusk.glass, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? Theme.Dusk.coral : Theme.Dusk.cardStroke, lineWidth: isSelected ? 2 : 1)
            }
            .overlay(alignment: .topTrailing) {
                if let days = plan.trialDays {
                    Text("\(days)-day free trial")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(.white)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .padding(.vertical, Theme.Spacing.xxs)
                        .background(Theme.breathGradient, in: .capsule)
                        .alignmentGuide(.top) { $0[VerticalAlignment.center] }
                        .padding(.trailing, Theme.Spacing.md)
                }
            }
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var mark: some View {
        Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
            .font(.title2)
            .foregroundStyle(isSelected ? Theme.Dusk.coral : Theme.Dusk.cardStroke)
            .contentTransition(.symbolEffect(.replace))
            .accessibilityHidden(true)
    }

    private var titles: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(plan.title)
                .font(Theme.Typeface.headline)
            Text(plan.id == .yearly ? "\(plan.displayPrice) a year" : "Billed monthly")
                .font(Theme.Typeface.caption)
                .opacity(0.7)
        }
    }

    private func price(alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 0) {
            Text(plan.displayPricePerMonth)
                .font(Theme.Typeface.title3.monospacedDigit())
            Text("a month")
                .font(Theme.Typeface.caption)
                .opacity(0.7)
        }
    }
}
