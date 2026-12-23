import SwiftUI

/// One plan in the All Plans sheet.
struct PlanRow: View {
    let plan: Plan
    let isSelected: Bool
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Side by side normally; stacked at accessibility text sizes so nothing truncates.
    private var stacked: Bool { typeSize.isAccessibilitySize }
    private var rowLayout: AnyLayout {
        stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xs))
                : AnyLayout(HStackLayout(spacing: Theme.Spacing.md))
    }
    private var titleLayout: AnyLayout {
        stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
                : AnyLayout(HStackLayout(spacing: Theme.Spacing.xs))
    }

    var body: some View {
        Button(action: action) {
            rowLayout {
                VStack(alignment: .leading, spacing: 2) {
                    titleLayout {
                        Text(plan.title).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                        if let days = plan.trialDays {
                            Text(days > 0 ? "FREE TRIAL" : "")
                                .font(Theme.Typeface.micro.weight(.bold))
                                .foregroundStyle(Theme.onAccent)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(.tint, in: .capsule)
                        }
                    }
                    Group {
                        if let days = plan.trialDays, plan.id == .yearly {
                            Text("Try \(days) days for free")
                        } else if plan.id == .lifetime {
                            Text("Buy once, keep it forever. No subscription.")
                        } else {
                            Text("Most flexible. Cancel anytime.")
                        }
                    }
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                }
                if !stacked { Spacer() }
                VStack(alignment: stacked ? .leading : .trailing, spacing: 0) {
                    Text("\(Text(plan.displayPrice).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)) \(Text(plan.period.isEmpty ? "once" : "/ " + plan.period.lowercased()).font(Theme.Typeface.caption).foregroundStyle(Theme.secondary))")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Theme.Spacing.md)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? AnyShapeStyle(.tint) : AnyShapeStyle(Theme.hairline), lineWidth: isSelected ? 2.5 : 1)
            }
            .contentShape(.rect)
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle(scale: 0.98))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
