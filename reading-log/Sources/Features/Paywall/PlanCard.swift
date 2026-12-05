import SwiftUI

/// One of the three plans: its length, its price and, on the yearly plan, what it saves against
/// paying monthly. The chosen card takes the accent border, a wash and a corner check.
struct PlanCard: View {
    let plan: Plan
    let savings: Int?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xxs) {
                Text(plan.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(plan.priceLine)
                    .font(Theme.Typeface.caption)
                    .monospacedDigit()
                    .foregroundStyle(Theme.muted)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, Theme.Spacing.xs)
            .frame(maxWidth: .infinity)
            .padding(.top, Theme.Spacing.xs)
            .frame(minHeight: Theme.Size.primaryButton + Theme.Spacing.section)
            .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline,
                                  lineWidth: isSelected ? Theme.Stroke.selected : Theme.Stroke.hairline)
            }
            .overlay(alignment: .top) {
                if let savings {
                    Text("SAVE \(savings)%")
                        .font(Theme.Typeface.badge)
                        .foregroundStyle(Theme.onGold)
                        .padding(.horizontal, Theme.Spacing.xs)
                        .padding(.vertical, Theme.Spacing.xxs)
                        .background(Theme.gold, in: .capsule)
                        .fixedSize()
                        .offset(y: -Theme.Spacing.md)
                }
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("\(plan.title), \(plan.priceLine)\(savings.map { ", save \($0) percent" } ?? "")")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
