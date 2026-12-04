import SwiftData
import SwiftUI

/// Current weight, how much is lost and how much is left, the chart with its ranges and Log weight.
struct WeightCard: View {
    let weights: [WeightEntry]
    let onLog: () -> Void

    @Environment(AppModel.self) private var model
    @State private var range = WeightRange.week
    @State private var lockedTaps = 0
    @Environment(\.dynamicTypeSize) private var typeSize

    private var profile: Profile { model.profile }
    private var current: Double { weights.last?.kilograms ?? profile.startWeightKg }
    private var lost: Double { max(0, profile.startWeightKg - current) }
    private var left: Double { max(0, current - profile.targetKg) }
    private var shown: [WeightEntry] {
        guard let start = range.start(from: .now) else { return weights }
        return weights.filter { $0.date >= start }
    }

    var body: some View {
        let stacked = typeSize.isAccessibilitySize
        let header = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline))
        let row = stacked ? AnyLayout(VStackLayout(spacing: Theme.Spacing.xs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
        let ranges = stacked ? AnyLayout(VStackLayout(spacing: Theme.Spacing.xs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.xs))
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            header {
                Text("Weight").font(Theme.Typeface.title2).foregroundStyle(Theme.ink)
                if !stacked { Spacer() }
                Text(Units.weight(current, metric: profile.usesMetric))
                    .font(Theme.Typeface.stat.monospacedDigit())
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText(value: current))
            }
            row {
                fact("Lost", Units.weight(lost, metric: profile.usesMetric), Theme.success)
                fact("To goal", Units.weight(left, metric: profile.usesMetric), Theme.apricot)
                fact("Goal", Units.weight(profile.targetKg, metric: profile.usesMetric), Theme.accent)
            }
            ranges {
                ForEach(WeightRange.allCases) { option in
                    rangeButton(option)
                }
            }
            WeightChart(entries: shown, goalKg: profile.targetKg, metric: profile.usesMetric)
                .animation(Motion.value, value: range)
            PrimaryButton(title: "Log weight", action: onLog)
        }
        .card(padding: Theme.Spacing.lg)
        .sensoryFeedback(.selection, trigger: range)
        .sensoryFeedback(.warning, trigger: lockedTaps)
    }

    private func fact(_ label: String, _ value: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(label).font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
            Text(value).font(Theme.Typeface.headline.monospacedDigit()).foregroundStyle(color)
                .lineLimit(1).minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.sm)
        .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.small))
        .accessibilityElement(children: .combine)
    }

    private func rangeButton(_ option: WeightRange) -> some View {
        let isSelected = option == range
        let locked = !option.isFree && !model.entitled
        return Button {
            if locked {
                lockedTaps += 1
                model.presentPaywall(.plans)
            } else {
                range = option
            }
        } label: {
            HStack(spacing: Theme.Spacing.xxs) {
                Text(option.title)
                if locked { Image(systemName: "lock.fill").font(.caption2) }
            }
            .font(Theme.Typeface.callout.weight(.semibold))
            .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
            .background(isSelected ? Theme.accent : Theme.well, in: .capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint(locked ? "PRO feature" : "")
    }
}
