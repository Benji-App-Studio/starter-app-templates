import SwiftUI

/// One plan as a column, three across: the badge, the length, the weekly price, the billed total,
/// the saving and a radio at the foot. Used at default text sizes; larger sizes fall back to `PlanCard` rows.
struct PlanColumn: View {
    let plan: Plan
    let savings: Int?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                Text(plan.badge ?? " ")
                    .font(Theme.Typeface.microBadge)
                    .foregroundStyle(plan.badge == nil ? .clear : (isSelected ? Theme.accent : Theme.apricotInk))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .accessibilityHidden(plan.badge == nil)
                Text(plan.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                VStack(spacing: 0) {
                    Text(plan.displayPricePerWeek)
                        .font(Theme.Typeface.callout.weight(.semibold).monospacedDigit())
                    Text("per week")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                Text(plan.displayPrice)
                    .font(Theme.Typeface.fine)
                    .foregroundStyle(Theme.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text(savings.map { "\($0)% off" } ?? " ")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(savings == nil ? .clear : Theme.success)
                    .accessibilityHidden(savings == nil)
                Spacer(minLength: Theme.Spacing.xxs)
                Radio(isOn: isSelected)
            }
            .padding(.horizontal, Theme.Spacing.xs)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline,
                                  lineWidth: isSelected ? Theme.Stroke.selected : Theme.Stroke.hairline)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(plan.title), \(plan.displayPricePerWeek) per week, \(plan.displayPrice)\(savings.map { ", \($0)% off" } ?? "")\(plan.badge.map { ", \($0.lowercased())" } ?? "")")
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}
