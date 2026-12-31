import Charts
import SwiftData
import SwiftUI

/// Weight, height or head size by age: the baby's own measurements on a thin line, tap a point for its
/// details, and the list of measurements below.
struct GrowthChartView: View {
    @State var metric: GrowthMetric
    let profileID: UUID
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Query(sort: \LogEntry.start) private var all: [LogEntry]
    @Query private var babies: [Baby]
    @State private var selected: UUID?
    @State private var drawn = false

    private struct Point: Identifiable {
        let entry: LogEntry
        let x: Double
        let value: Double
        var id: UUID { entry.id }
    }

    private var baby: Baby? { babies.first { $0.id == profileID } }

    /// Born babies are plotted by age in months; otherwise by days since the first measurement.
    private var birth: Date? { baby.flatMap { $0.isBorn ? $0.birthDate : nil } }

    private var points: [Point] {
        let list = all.filter { $0.profileID == profileID && $0.kind == .growth }
        let origin = birth ?? list.first?.start ?? .now
        return list.compactMap { entry in
            metric.value(entry).map { value in
                let x = birth != nil
                    ? GrowthMetric.months(from: origin, to: entry.start)
                    : entry.start.timeIntervalSince(origin) / 86_400
                return Point(entry: entry, x: x, value: value)
            }
        }
    }

    private var xUnit: String { birth != nil ? "months" : "days" }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                SegmentedPicker(options: GrowthMetric.allCases.map { ($0, $0.title) }, selection: $metric)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.md)
                if points.isEmpty {
                    EmptyNote(icon: metric.icon, title: "No \(metric.title.lowercased()) measurements yet",
                              message: "Add one with the Add button and it will appear here.")
                } else {
                    chart
                    ListSection(title: "Measurements") {
                        ForEach(points.reversed()) { point in
                            TimelineRow(entry: point.entry, showsDate: true) { navigator.edit(point.entry) }
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.xl)
                }
                Text("\(AppConfig.name) plots only the measurements you enter. Ask your pediatrician how they compare with growth charts.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.lg)
            }
            .padding(.bottom, Theme.Spacing.section)
        }
        .background(Theme.background)
        .navigationTitle("Growth")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Add", systemImage: "plus") { navigator.log(.growth, for: profileID, model: model) }
            }
        }
        .onAppear { withAnimation(Motion.fill) { drawn = true } }
        .onChange(of: metric) { selected = nil }
        .animation(Motion.step, value: metric)
        .animation(Motion.quick, value: selected)
        .sensoryFeedback(.selection, trigger: selected)
    }

    private var chart: some View {
        let list = points
        let base = list.first?.value ?? 0
        let chosen = list.first { $0.id == selected }
        return VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(metric.unit(model.units.body))
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
            Chart {
                ForEach(list) { point in
                    LineMark(x: .value("Age", point.x), y: .value(metric.title, plotted(drawn ? point.value : base)))
                        .foregroundStyle(Theme.accent)
                        .lineStyle(StrokeStyle(lineWidth: 1.5))
                        .interpolationMethod(.monotone)
                    PointMark(x: .value("Age", point.x), y: .value(metric.title, plotted(drawn ? point.value : base)))
                        .foregroundStyle(Theme.accent)
                        .symbolSize(point.id == selected ? 0 : 40)
                }
                if let chosen {
                    PointMark(x: .value("Age", chosen.x), y: .value(metric.title, plotted(chosen.value)))
                        .symbol {
                            Circle().strokeBorder(Theme.ink, lineWidth: 1.5)
                                .background(Theme.surface, in: .circle)
                                .frame(width: 20, height: 20)
                        }
                }
            }
            .chartYScale(domain: .automatic(includesZero: false))
            .chartXScale(domain: .automatic(includesZero: true))
            .chartYAxis {
                AxisMarks(position: .leading) { _ in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 1, dash: [3, 3])).foregroundStyle(Theme.hairline)
                    AxisValueLabel().foregroundStyle(Theme.secondary)
                }
            }
            .chartXAxis {
                AxisMarks { _ in
                    AxisValueLabel().foregroundStyle(Theme.secondary)
                }
            }
            .chartXAxisLabel(position: .bottomTrailing) {
                Text(xUnit).font(Theme.Typeface.micro).foregroundStyle(Theme.secondary)
            }
            .chartOverlay { proxy in
                GeometryReader { geometry in
                    Rectangle().fill(.clear).contentShape(.rect)
                        .onTapGesture { location in
                            guard let frame = proxy.plotFrame else { return }
                            let origin = geometry[frame].origin
                            let x = location.x - origin.x
                            let nearest = list.min { a, b in
                                abs((proxy.position(forX: a.x) ?? 0) - x) < abs((proxy.position(forX: b.x) ?? 0) - x)
                            }
                            selected = nearest?.id == selected ? nil : nearest?.id
                        }
                }
            }
            .frame(height: 280)
            .overlay(alignment: .bottomTrailing) {
                if let chosen { callout(chosen).padding(.bottom, 36).transition(Unfold()) }
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(metric.title) chart, \(list.count) measurements, latest \(metric.format(list.last?.value ?? 0, in: model.units.body))")
        }
        .padding(Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .padding(.horizontal, Theme.Spacing.gutter)
    }

    private func plotted(_ value: Double) -> Double { metric.plotted(value, in: model.units.body) }

    private func callout(_ point: Point) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: Theme.Spacing.xs) {
                Text(point.entry.start.formatted(date: .abbreviated, time: .omitted))
                Rectangle().fill(Theme.hairline).frame(width: 1, height: 16)
                Button { navigator.edit(point.entry) } label: {
                    Text("Edit")
                        .fontWeight(.semibold)
                        .frame(minHeight: Theme.Size.minTap)
                        .contentShape(.rect)
                }
                Spacer(minLength: Theme.Spacing.xs)
                Button { selected = nil } label: {
                    Label("Close", systemImage: "xmark")
                        .labelStyle(.iconOnly)
                        .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
                        .contentShape(.rect)
                }
            }
            .font(Theme.Typeface.callout)
            .foregroundStyle(Theme.ink)
            .padding(.leading, Theme.Spacing.sm)
            .background(Theme.raised)
            VStack(alignment: .leading, spacing: 2) {
                Text("\(metric.title) **\(metric.format(point.value, in: model.units.body))**")
                if let birth {
                    let age = Calendar.current.dateComponents([.month, .day], from: birth, to: point.entry.start)
                    Text("Age **\(max(0, age.month ?? 0))m \(max(0, age.day ?? 0))d**")
                }
            }
            .font(Theme.Typeface.callout)
            .foregroundStyle(Theme.ink)
            .padding(Theme.Spacing.sm)
        }
        .frame(width: 230)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.field))
        .clipShape(.rect(cornerRadius: Theme.Radius.field))
        .shadow(color: Theme.ink.opacity(0.12), radius: 12, y: 4)
    }
}
