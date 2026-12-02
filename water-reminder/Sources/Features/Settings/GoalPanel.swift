import SwiftUI

/// The daily goal as the one raised object in Settings: a full glass beside the goal set large,
/// how many standard glasses it comes to, where the number came from, and the actions to change it
/// or go back to the recommendation.
struct GoalPanel: View {
    let goalMl: Int
    let recommendedMl: Int
    let isCustom: Bool
    let unit: VolumeUnit
    let onChange: () -> Void
    let onUseRecommended: () -> Void

    private var glasses: Int { GlassPlan(totalMl: 0, goalMl: goalMl).count }

    private var source: String {
        isCustom
            ? "Set by you. Your answers recommend \(Volume.amount(recommendedMl, in: unit))."
            : "Recommended from your weight, activity and weather."
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(spacing: Theme.Spacing.md) {
                StillGlass(level: 1)
                    .frame(width: Theme.Size.panelGlass)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("Daily goal")
                        .font(Theme.Typeface.subheadline)
                        .foregroundStyle(Theme.secondary)
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                        Text(Volume.value(goalMl, in: unit), format: .number)
                            .font(Theme.Typeface.numeralLarge)
                            .monospacedDigit()
                            .foregroundStyle(Theme.ink)
                            .contentTransition(.numericText(value: Double(goalMl)))
                            .lineLimit(1)
                            .minimumScaleFactor(Theme.Scale.hero)
                        Text(unit.symbol)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.secondary)
                    }
                    Text("About \(glasses) glasses of \(Volume.amount(Volume.glassMl, in: unit))")
                        .font(Theme.Typeface.subheadline)
                        .foregroundStyle(Theme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .accessibilityElement(children: .combine)

            Text(source)
                .font(Theme.Typeface.subheadline)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)

            ViewThatFits(in: .horizontal) {
                HStack(spacing: Theme.Spacing.sm) {
                    QuietButton(title: "Change goal", action: onChange)
                    if isCustom {
                        QuietButton(title: "Use \(Volume.amount(recommendedMl, in: unit))", action: onUseRecommended)
                    }
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    QuietButton(title: "Change goal", action: onChange)
                    if isCustom {
                        QuietButton(title: "Use \(Volume.amount(recommendedMl, in: unit))", action: onUseRecommended)
                    }
                }
            }
        }
        .padding(Theme.Spacing.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.panel))
        .animation(Motion.quick, value: goalMl)
    }
}
