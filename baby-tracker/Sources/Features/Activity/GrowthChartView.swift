import Charts
import SwiftData
import SwiftUI

/// Weight, height or head size over time: the baby's own measurements only, plus the list of entries.
struct GrowthChartView: View {
    @State var metric: GrowthMetric
    let profileID: UUID
    @Environment(AppModel.self) private var model
    @Query(sort: \LogEntry.start) private var all: [LogEntry]
    @State private var route: LogRoute?
    @State private var drawn = false

    private var points: [(date: Date, value: Double, entry: LogEntry)] {
        all.filter { $0.profileID == profileID && $0.kind == .growth }
            .compactMap { entry in metric.value(entry).map { (entry.start, $0, entry) } }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                SegmentedPicker(options: GrowthMetric.allCases.map { ($0, $0.title) }, selection: $metric)
                if points.isEmpty {
                    EmptyNote(icon: "icon-growth", title: "No \(metric.title) measurements have been recorded",
                              message: "Add one with the + button and it will appear here.")
                        .cardSurface()
                } else {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text(metric.format(points.last?.value ?? 0))
                            .font(Theme.Typeface.metric)
                            .foregroundStyle(Theme.ink)
                            .contentTransition(.numericText())
                        Text("Latest, \(Format.day(points.last?.date ?? .now))")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                        Chart(points, id: \.entry.id) { point in
                            LineMark(x: .value("Date", point.date), y: .value(metric.title, drawn ? point.value : (points.first?.value ?? 0)))
                                .foregroundStyle(Theme.accent)
                                .interpolationMethod(.monotone)
                            PointMark(x: .value("Date", point.date), y: .value(metric.title, drawn ? point.value : (points.first?.value ?? 0)))
                                .foregroundStyle(Theme.accent)
                        }
                        .chartYScale(domain: .automatic(includesZero: false))
                        .chartYAxisLabel(metric.unit)
                        .frame(height: 220)
                    }
                    .padding(Theme.Spacing.md)
                    .cardSurface()

                    VStack(spacing: 0) {
                        ForEach(points.reversed(), id: \.entry.id) { point in
                            CardEntryRow(entry: point.entry) { route = .edit(point.entry) }
                                .padding(.horizontal, Theme.Spacing.md)
                        }
                    }
                    .cardSurface()
                }
                Text("Nestling plots only the measurements you enter. Ask your pediatrician how they compare with growth charts.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .padding(Theme.Spacing.gutter)
        }
        .background(Theme.background)
        .navigationTitle("Growth")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Add", systemImage: "plus") { route = .new(.growth, profileID) }
                    .disabled(model.isReadOnly)
            }
        }
        .sheet(item: $route) { LogSheet(draft: $0.draft) }
        .onAppear { withAnimation(Motion.fill) { drawn = true } }
        .animation(Motion.step, value: metric)
    }
}
