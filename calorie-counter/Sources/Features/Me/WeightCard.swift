import Charts
import SwiftUI

/// The weight as a line, with the goal and the month it is likely to be reached.
struct WeightCard: View {
    let entries: [WeightEntry]
    @Environment(AppModel.self) private var model
    @State private var isAdding = false
    @State private var showsAll = false

    private var imperial: Bool { model.answers.imperial }
    private var goal: Double? { model.answers.targetKg }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Weight").font(Theme.Typeface.heading).foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
            if let last = entries.last {
                TextFitStack(alignment: .firstTextBaseline) {
                    Text(Units.weight(last.kg, imperial: imperial)).font(Theme.Typeface.bigNumber).foregroundStyle(Theme.ink)
                    if let change { Text(change).font(Theme.Typeface.callout).foregroundStyle(Theme.body) }
                }
                .accessibilityElement(children: .combine)
                if entries.count > 1 { chart }
                if let forecast { Text(forecast).font(Theme.Typeface.callout).foregroundStyle(Theme.body) }
            } else {
                Text("Once a week is enough. Same day, same time, before breakfast.").font(Theme.Typeface.body).foregroundStyle(Theme.body)
            }
            TextFitStack {
                Button("Add weight") { isAdding = true }.buttonStyle(.strongChip)
                if !entries.isEmpty { Button("All") { showsAll = true }.buttonStyle(.chip).accessibilityLabel("All weights") }
            }
        }
        .card()
        .sheet(isPresented: $isAdding) { WeightSheet(latest: entries.last?.kg ?? model.answers.weightKg) }
        .sheet(isPresented: $showsAll) { WeightListSheet() }
    }

    private var change: String? {
        guard let first = entries.first, let last = entries.last, entries.count > 1 else { return nil }
        let difference = last.kg - first.kg
        guard abs(difference) >= 0.05 else { return "the same since \(Self.day(first.date))" }
        return "\(Units.weight(abs(difference), imperial: imperial)) \(difference < 0 ? "less" : "more") since \(Self.day(first.date))"
    }

    private var forecast: String? {
        guard let goal, let last = entries.last else { return nil }
        let text = Units.weight(goal, imperial: imperial)
        if model.answers.goal == .lose && last.kg <= goal || model.answers.goal == .muscle && last.kg >= goal { return "You reached your goal of \(text)." }
        guard let date = Prediction.goalDate(model.answers, target: model.dailyTarget, from: last.kg, start: .now) else { return "Your goal is \(text)." }
        return "At this pace you reach \(text) around \(date.formatted(.dateTime.month(.wide).year()))."
    }

    private var chart: some View {
        let scale = imperial ? Units.poundsPerKilo : 1
        let values = (entries.map(\.kg) + (goal.map { [$0] } ?? [])).map { $0 * scale }
        let low = (values.min() ?? 0) - 1, high = (values.max() ?? 1) + 1
        return Chart {
            ForEach(entries) { entry in
                LineMark(x: .value("Day", entry.date), y: .value("Weight", entry.kg * scale))
                    .interpolationMethod(.monotone)
                    .lineStyle(StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
                    .foregroundStyle(Theme.accent)
                if entries.count < 20 || entry == entries.last {
                    PointMark(x: .value("Day", entry.date), y: .value("Weight", entry.kg * scale)).symbolSize(60).foregroundStyle(Theme.accent)
                }
            }
            if let goal {
                RuleMark(y: .value("Goal", goal * scale))
                    .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, dash: [2, 6]))
                    .foregroundStyle(Theme.leaf)
                    .annotation(position: .top, alignment: .leading) { Text("Goal").font(Theme.Typeface.caption).foregroundStyle(Theme.leaf) }
            }
        }
        .chartYScale(domain: low...high)
        .chartXAxis { AxisMarks(values: .automatic(desiredCount: 4)) { _ in AxisValueLabel(format: .dateTime.month(.abbreviated).day()).font(Theme.Typeface.caption).foregroundStyle(Theme.muted) } }
        .chartYAxis { AxisMarks(values: .automatic(desiredCount: 3)) { _ in
            AxisGridLine().foregroundStyle(Theme.hairline)
            AxisValueLabel().font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
        } }
        .frame(height: 170)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .padding(.vertical, Theme.Spacing.xs)
    }

    private static func day(_ date: Date) -> String { date.formatted(.dateTime.month(.abbreviated).day()) }
}
