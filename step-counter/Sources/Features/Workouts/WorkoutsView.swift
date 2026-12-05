import Charts
import SwiftData
import SwiftUI

/// Totals for the week, month or year, a chart of minutes, and every workout.
struct WorkoutsView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(Profile.self) private var profile
    @Query(sort: \WorkoutRecord.start, order: .reverse) private var workouts: [WorkoutRecord]
    @State private var period = WorkoutPeriod.week
    @State private var showsStart = false

    private var calendar: Calendar { DateMath.calendar(weekStartsMonday: profile.weekStartsMonday) }
    private var interval: DateInterval {
        calendar.dateInterval(of: period.component, for: .now) ?? DateInterval(start: .now, duration: 1)
    }
    private var inPeriod: [WorkoutRecord] { workouts.filter { interval.contains($0.start) } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    Picker("Period", selection: $period) {
                        ForEach(WorkoutPeriod.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    summary
                    PrimaryButton(title: "Start workout") { showsStart = true }
                    if workouts.isEmpty {
                        empty
                    } else {
                        SectionHeader(title: "History")
                        VStack(spacing: 0) {
                            ForEach(workouts) { workout in
                                NavigationLink {
                                    WorkoutDetailView(workout: workout)
                                } label: {
                                    WorkoutRow(workout: workout)
                                        .padding(.vertical, Theme.Spacing.sm)
                                }
                                .buttonStyle(CardPressStyle())
                                if workout.id != workouts.last?.id {
                                    Divider().overlay(Theme.hairline)
                                }
                            }
                        }
                        .card(padding: Theme.Spacing.md)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
                .animation(Motion.gated(Motion.step, reduceMotion: reduceMotion), value: period)
            }
            .background(Theme.background)
            .navigationTitle("Workouts")
            .sensoryFeedback(.selection, trigger: period)
            .workoutLauncher(isPresented: $showsStart)
        }
    }

    private var summary: some View {
        let minutes = Int(inPeriod.reduce(0) { $0 + $1.duration } / 60)
        let distance = inPeriod.reduce(0) { $0 + $1.distance }
        return VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Theme.Spacing.lg) { stats(minutes: minutes, distance: distance) }
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) { stats(minutes: minutes, distance: distance) }
            }
            Chart(buckets, id: \.start) { bucket in
                BarMark(x: .value("Date", bucket.start, unit: period.bucket), y: .value("Minutes", bucket.minutes))
                    .foregroundStyle(Theme.accent)
                    .clipShape(.rect(cornerRadius: Theme.Radius.bar))
            }
            .chartXScale(domain: interval.start...interval.end)
            .chartYAxis {
                AxisMarks(position: .leading) { AxisGridLine().foregroundStyle(Theme.hairline); AxisValueLabel() }
            }
            .frame(height: Theme.Size.chartMedium)
            .dynamicTypeSize(...Theme.TypeCap.chart)
            .overlay {
                if inPeriod.isEmpty {
                    Text("No workouts this \(period.rawValue)")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                }
            }
            .accessibilityLabel("Workout minutes this \(period.rawValue)")
        }
        .card()
    }

    @ViewBuilder
    private func stats(minutes: Int, distance: Double) -> some View {
        stat("Workouts", "\(inPeriod.count)")
        stat("Time", Formats.minutes(minutes))
        stat("Distance", Formats.distanceWithUnit(distance, units: profile.units))
    }

    private var buckets: [(start: Date, minutes: Double)] {
        var totals: [Date: Double] = [:]
        for workout in inPeriod {
            guard let start = calendar.dateInterval(of: period.bucket, for: workout.start)?.start else { continue }
            totals[start, default: 0] += workout.duration / 60
        }
        return totals.map { ($0.key, $0.value) }.sorted { $0.start < $1.start }
    }

    private func stat(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(title)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
            Text(value)
                .font(Theme.Typeface.number)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .accessibilityElement(children: .combine)
    }

    private var empty: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Mascot(pose: .walk, size: Theme.Size.mascotMedium)
            Text("No workouts yet")
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
            Text("Start one to record your time, steps, pace and route.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .card(padding: Theme.Spacing.lg)
    }
}
