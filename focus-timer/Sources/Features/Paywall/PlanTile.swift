import SwiftUI

/// One of the three plans side by side: name, price, period, and the yearly saving on its badge.
struct PlanTile: View {
    let plan: Plan
    let saving: Int?
    let selected: Bool
    let action: () -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Theme.Radius.tile, style: .continuous)
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xxs) {
                Text(plan.title)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.inkSoft)
                Text(plan.displayPrice)
                    .font(Theme.Typeface.label)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Typeface.fit)
                Text(plan.periodLabel)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.inkSoft)
                if plan.id == .yearly, let monthly = plan.displayPricePerMonth {
                    Text("\(monthly)/MO")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.inkSoft)
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Typeface.fit)
                }
            }
            .padding(.vertical, Theme.Spacing.md)
            .padding(.horizontal, Theme.Spacing.xxs)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.planTile)
            .background(shape.fill(selected ? Theme.paper : Theme.creamDeep))
            .overlay(shape.strokeBorder(Theme.ink, lineWidth: Theme.Stroke.thin))
            // The chosen plan wears a thick sage ring outside its outline.
            .padding(selected ? Theme.Spacing.xs : 0)
            .background {
                if selected {
                    let ring = RoundedRectangle(cornerRadius: Theme.Radius.tile + Theme.Spacing.xs, style: .continuous)
                    ring.fill(Theme.sage)
                    ring.strokeBorder(Theme.ink, lineWidth: Theme.Stroke.ink)
                }
            }
            .padding(selected ? 0 : Theme.Spacing.xs)
            .overlay(alignment: .top) {
                if let saving {
                    Text("SAVE \(saving)%")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(Theme.honey))
                        .overlay(Capsule().strokeBorder(Theme.ink, lineWidth: Theme.Stroke.thin))
                        .offset(y: -Theme.Spacing.sm)
                        .fixedSize()
                }
            }
            .contentShape(shape)
            .animation(Motion.quick, value: selected)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("\(plan.title.capitalized), \(plan.displayPrice) \(plan.period.isEmpty ? "once" : "per \(plan.period)")")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
