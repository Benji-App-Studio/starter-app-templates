import SwiftUI

/// One plan: its length, the price (per week for the longer plan) and the computed saving. The
/// selected card takes the accent border and a check badge on top.
struct PlanCard: View {
    let plan: Plan
    let savings: Int?
    let isSelected: Bool
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                Text(plan.title)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                if plan.weeks > 1 {
                    Text("\(plan.displayPricePerWeek)/week")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text("\(plan.displayPrice) \(plan.period)")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                } else {
                    Text(plan.displayPrice)
                        .font(Theme.Typeface.stat)
                        .foregroundStyle(Theme.ink)
                }
                if let savings {
                    Text("SAVE \(savings)%")
                        .font(Theme.Typeface.badge)
                        .foregroundStyle(Theme.sage)
                }
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 104)
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.vertical, Theme.Spacing.md)
            .padding(.top, typeSize.isAccessibilitySize ? Theme.Spacing.md : 0)
            .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: Theme.Stroke.selected)
            }
            .overlay(alignment: .top) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title3)
                    .foregroundStyle(Theme.onAccent, Theme.accent)
                    .background(Theme.background, in: .circle)
                    .offset(y: -Theme.Spacing.sm)
                    .scaleEffect(isSelected ? 1 : 0.6)
                    .opacity(isSelected ? 1 : 0)
                    .accessibilityHidden(true)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
