import Charts
import SwiftData
import SwiftUI

/// The last weight, its line, and where it should go when a goal is set.
struct WeightCard: View {
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Environment(DayClock.self) private var clock
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]
    @State private var range = WeightRange.week

    private var profile: Profile { model.profile }
    private var metric: Bool { profile.usesMetric }
    private var shown: [WeightEntry] {
        guard let start = range.start(from: clock.now) else { return weights }
        return weights.filter { $0.date >= start }
    }

    var body: some View {
        Card(padding: Theme.Spacing.md, spacing: Theme.Spacing.sm) {
            HStack(alignment: .firstTextBaseline) {
                CardTitle("Weight")
                Spacer(minLength: Theme.Spacing.xs)
                if let last = weights.last {
                    Text(Units.weight(last.kilograms, metric: metric)).font(Theme.Typeface.number).foregroundStyle(Theme.ink).contentTransition(.numericText(value: last.kilograms))
                }
            }
            if weights.isEmpty {
                Text("Nothing written down yet.").font(Theme.Typeface.note).foregroundStyle(Theme.secondary)
            } else {
                if let words { Text(words).font(Theme.Typeface.note).foregroundStyle(Theme.secondary) }
                chart
                ranges
            }
            Button { navigator.sheet = .weight } label: {
                Label("Add a weight", systemImage: "plus")
                    .font(Theme.Typeface.button).foregroundStyle(Theme.accentInk)
                    .frame(maxWidth: .infinity, minHeight: 50).background(Theme.well, in: .capsule).contentShape(.capsule)
            }
            .buttonStyle(SinkStyle())
        }
        .animation(Motion.amount, value: weights.count)
    }

    private var words: String? {
        guard let first = shown.first, let last = shown.last, shown.count > 1 else { return profile.targetKg.map { "Goal \(Units.weight($0, metric: metric))" } }
        let change = last.kilograms - first.kilograms
        let moved = abs(change) < 0.1 ? "The same as at the start" : "\(Units.weight(abs(change), metric: metric)) \(change < 0 ? "less" : "more") than at the start"
        return profile.targetKg.map { "\(moved). Goal \(Units.weight($0, metric: metric))." } ?? "\(moved)."
    }

    private var chart: some View {
        let values = shown.map { Units.weightValue($0.kilograms, metric: metric) } + (profile.targetKg.map { [Units.weightValue($0, metric: metric)] } ?? [])
        let low = (values.min() ?? 0) - 1, high = (values.max() ?? 1) + 1
        return Chart {
            if let target = profile.targetKg {
                RuleMark(y: .value("Goal", Units.weightValue(target, metric: metric))).foregroundStyle(Theme.honey).lineStyle(StrokeStyle(lineWidth: 2, dash: [5, 5]))
            }
            ForEach(shown) { entry in
                LineMark(x: .value("Day", entry.date), y: .value("Weight", Units.weightValue(entry.kilograms, metric: metric)))
                    .interpolationMethod(.monotone).foregroundStyle(Theme.accentInk).lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
                PointMark(x: .value("Day", entry.date), y: .value("Weight", Units.weightValue(entry.kilograms, metric: metric))).foregroundStyle(Theme.accentInk).symbolSize(34)
            }
        }
        .chartYScale(domain: low...high)
        .chartYAxis { AxisMarks(values: .automatic(desiredCount: 3)) { AxisGridLine().foregroundStyle(Theme.line); AxisValueLabel().foregroundStyle(Theme.secondary) } }
        .chartXAxis { AxisMarks(values: .automatic(desiredCount: 4)) { AxisValueLabel(format: .dateTime.day().month(.abbreviated)).foregroundStyle(Theme.secondary) } }
        .frame(height: 150)
        // Larger dates would touch.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityLabel("Weight, \(range.title)")
    }

    private var ranges: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(WeightRange.allCases) { option in
                let isLocked = !option.isFree && !model.entitled, isOn = option == range
                Button {
                    if isLocked { navigator.askPrice(.weight) } else { withAnimation(Motion.quick) { range = option } }
                } label: {
                    HStack(spacing: 5) {
                        Text(option.title)
                        if isLocked { Image(systemName: "lock.fill").font(.caption2) }
                    }
                    .font(Theme.Typeface.note.weight(.semibold))
                    .foregroundStyle(isOn ? Theme.onAccent : Theme.ink)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.hit)
                    .background(isOn ? Theme.accent : Theme.well, in: .capsule)
                    .contentShape(.capsule)
                }
                .buttonStyle(SinkStyle())
                .accessibilityAddTraits(isOn ? .isSelected : [])
                .accessibilityHint(isLocked ? "Part of Pro" : "")
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .sensoryFeedback(.selection, trigger: range)
    }
}
