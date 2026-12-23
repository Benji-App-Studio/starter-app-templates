import Charts
import SwiftData
import SwiftUI

/// Weight trend, BMI, goal and every entry.
struct WeightView: View {
    @Environment(Profile.self) private var profile
    @Environment(\.modelContext) private var context
    @Query(sort: \WeightEntry.date, order: .reverse) private var entries: [WeightEntry]
    @State private var showsLog = false

    private var latest: WeightEntry? { entries.first }

    var body: some View {
        List {
            Section {
                summary
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            }
            if !entries.isEmpty {
                Section("History") {
                    ForEach(entries) { entry in
                        HStack {
                            Text(entry.date.formatted(.dateTime.day().month().year()))
                                .foregroundStyle(Theme.ink)
                            Spacer()
                            Text("\(Formats.weight(entry.kilograms, units: profile.units)) \(profile.units.weightSymbol)")
                                .monospacedDigit()
                                .foregroundStyle(Theme.secondary)
                        }
                        .frame(minHeight: Theme.Size.tap)
                    }
                    .onDelete(perform: delete)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle("Weight")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Log weight", systemImage: "plus") { showsLog = true }
            }
        }
        .sheet(isPresented: $showsLog) { LogWeightSheet() }
        .sensoryFeedback(.impact(weight: .medium), trigger: entries.count) { old, new in new < old }
    }

    private var summary: some View {
        VStack(spacing: Theme.Spacing.md) {
            if entries.isEmpty {
                VStack(spacing: Theme.Spacing.md) {
                    Mascot(pose: .flag, size: Theme.Size.mascotList)
                    Text("No weigh-ins yet")
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.ink)
                    Text("Log your weight once a week to see the trend and your BMI.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .multilineTextAlignment(.center)
                    PrimaryButton(title: "Log weight") { showsLog = true }
                }
                .card(padding: Theme.Spacing.lg)
            } else {
                chartCard
                bmiCard
            }
            goalCard
        }
    }

    private var chartCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("Latest")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                    Text("\(Formats.weight(latest?.kilograms ?? 0, units: profile.units)) \(profile.units.weightSymbol)")
                        .font(Theme.Typeface.title)
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                }
                Spacer()
                if let first = entries.last, let latest, entries.count > 1 {
                    let change = latest.kilograms - first.kilograms
                    Label("\(change > 0 ? "+" : "")\(Formats.weight(change, units: profile.units)) \(profile.units.weightSymbol)",
                          systemImage: change <= 0 ? "arrow.down.right" : "arrow.up.right")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(change <= 0 ? Theme.mint : Theme.Metric.calories)
                }
            }
            Chart {
                ForEach(entries) { entry in
                    LineMark(x: .value("Date", entry.date), y: .value("Weight", display(entry.kilograms)))
                        .foregroundStyle(Theme.Metric.weight)
                        .interpolationMethod(.catmullRom)
                    PointMark(x: .value("Date", entry.date), y: .value("Weight", display(entry.kilograms)))
                        .foregroundStyle(Theme.Metric.weight)
                        .symbolSize(18)
                }
                if let goal = profile.weightGoalKg {
                    RuleMark(y: .value("Goal", display(goal)))
                        .foregroundStyle(Theme.accent)
                        .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                        .annotation(position: .top, alignment: .leading) {
                            Text("Goal").font(Theme.Typeface.caption).foregroundStyle(Theme.accent)
                        }
                }
            }
            .chartYScale(domain: .automatic(includesZero: false))
            .frame(height: Theme.Size.chart)
        }
        .card()
    }

    private var bmiCard: some View {
        let category = BMICategory(bmi: profile.bmi)
        return VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack {
                Text("BMI")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Text(profile.bmi.formatted(.number.precision(.fractionLength(1))))
                    .font(Theme.Typeface.headline)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                Text(category.title)
                    .font(Theme.Typeface.micro)
                    .foregroundStyle(category.color)
                    .padding(.horizontal, Theme.Spacing.xs)
                    .padding(.vertical, 3)
                    .background(category.color.opacity(0.15), in: .capsule)
            }
            BMIScale(bmi: profile.bmi)
            Text("Body mass index from your latest weight and your height. A rough guide, not a diagnosis.")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .card()
    }

    private var goalCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Goal weight")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            let goal = profile.weightGoalKg ?? profile.weightKg
            ValueStepper(value: Formats.weight(goal, units: profile.units), unit: profile.units.weightSymbol,
                         canDecrease: goal > 35, canIncrease: goal < 250,
                         decrease: { stepGoal(-1) }, increase: { stepGoal(1) })
            Text("Pick a goal you can keep. About 7,700 kcal makes a kilogram, so walking off 500 kcal a day more than you eat takes roughly two weeks per kilogram.")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .card()
        .sensoryFeedback(.selection, trigger: profile.weightGoalKg)
    }

    private func display(_ kilograms: Double) -> Double {
        profile.units == .metric ? kilograms : kilograms * 2.204_62
    }

    /// Half a kilogram or one pound per press.
    private func stepGoal(_ direction: Double) {
        let step = profile.units == .metric ? 0.5 : 1 / 2.204_62
        let current = profile.weightGoalKg ?? profile.weightKg
        withAnimation(Motion.quick) { profile.weightGoalKg = (current + direction * step) }
    }

    private func delete(at offsets: IndexSet) {
        for offset in offsets { context.delete(entries[offset]) }
        try? context.save()
        if let newest = entries.first(where: { !$0.isDeleted }) { profile.weightKg = newest.kilograms }
    }
}
