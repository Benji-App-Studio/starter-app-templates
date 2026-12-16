import Charts
import SwiftData
import SwiftUI

/// Habit stats: "Overall ⌄" or one habit, a strip of habit icons to switch, then the numbers.
/// Overall shows today's ring, best streaks, perfect days, a month of all habits and eight weeks.
struct StatsView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(filter: #Predicate<Habit> { !$0.isArchived }, sort: \Habit.sortOrder) private var habits: [Habit]
    @State private var selectedID: UUID?
    /// 0 to 1 as the ring and the eight-week bars grow in on the first visit.
    @State private var grown = 0.0

    private var selected: Habit? { habits.first { $0.id == selectedID } }

    var body: some View {
        VStack(spacing: 0) {
            ScreenHeader(title: selected?.name ?? "Overall") {
                EmptyView()
            } trailing: {
                EmptyView()
            }
            if habits.isEmpty {
                ContentUnavailableView("No stats yet", systemImage: "chart.bar", description: Text("Add a habit on Home to see its stats here."))
                    .foregroundStyle(Theme.secondary)
            } else {
                iconStrip
                ScrollView {
                    Group {
                        if let selected {
                            HabitStatSection(habit: selected)
                        } else {
                            overall
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.bottom, Theme.Spacing.xxl)
                }
                .scrollIndicators(.hidden)
            }
        }
        .background(Theme.background)
        .animation(Motion.unlessReduced(Motion.quick, reduceMotion), value: selectedID)
        .fillIn(.stats, progress: $grown)
        .sensoryFeedback(.selection, trigger: selectedID)
    }

    private var iconStrip: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Theme.Spacing.xs) {
                Chip(title: "Overall", isSelected: selectedID == nil) { selectedID = nil }
                ForEach(habits) { habit in
                    Button { selectedID = habit.id } label: {
                        Image(habit.icon)
                            .resizable()
                            .scaledToFit()
                            .padding(Theme.Spacing.xs)
                            .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                            .background(selectedID == habit.id ? habit.color.fill : Theme.surface, in: .circle)
                            .overlay(Circle().stroke(selectedID == habit.id ? habit.color.solid : .clear, lineWidth: Theme.Line.selection))
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel(habit.name)
                    .accessibilityAddTraits(selectedID == habit.id ? .isSelected : [])
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.xs)
        }
        .scrollIndicators(.hidden)
    }

    private var overall: some View {
        let records = habits.map(\.record)
        let today = StreakMath.daySummary(records, on: .now)
        let best = habits.map { StreakMath.stats(for: $0.record, today: .now).bestStreak }.max() ?? 0
        let weeks = StreakMath.weeklyRates(records, today: .now, weeks: 8)
        return VStack(spacing: Theme.Spacing.md) {
            HStack(spacing: Theme.Spacing.lg) {
                ZStack {
                    Circle().stroke(Theme.track, lineWidth: Theme.Size.ringStroke)
                    Circle()
                        .trim(from: 0, to: today.scheduled == 0 ? 0 : grown * Double(today.done) / Double(today.scheduled))
                        .stroke(Theme.accent, style: StrokeStyle(lineWidth: Theme.Size.ringStroke, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .animation(reduceMotion ? nil : Motion.fill, value: today.done)
                    Text("\(today.done)/\(today.scheduled)")
                        .font(Theme.Typeface.numeralSmall)
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                }
                .frame(width: Theme.Size.donut, height: Theme.Size.donut)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Today")
                .accessibilityValue("\(today.done) of \(today.scheduled) done")
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("Today").font(Theme.Typeface.heading).foregroundStyle(Theme.ink)
                    Text(today.scheduled == 0 ? "Nothing due today." : "\(today.scheduled - today.done) to go")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                }
                Spacer(minLength: 0)
            }
            .card()
            LazyVGrid(columns: [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible())], spacing: Theme.Spacing.sm) {
                StatTile(title: "Best streak", value: "\(best)", unit: best == 1 ? "day" : "days", image: "flame", color: .peach)
                StatTile(title: "Perfect days", value: "\(StreakMath.perfectDays(records, today: .now))", unit: "days", image: "sparkle", color: .sky)
            }
            MonthCalendar(color: .rose) { date in
                let summary = StreakMath.daySummary(records, on: date)
                return summary.scheduled == 0 ? nil : Double(summary.done) / Double(summary.scheduled)
            }
            .card()
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("Last 8 weeks").font(Theme.Typeface.heading).foregroundStyle(Theme.ink)
                Chart(weeks) { week in
                    BarMark(
                        x: .value("Week", week.start, unit: .weekOfYear),
                        y: .value("Done", (week.rate ?? 0) * 100 * grown)
                    )
                    .foregroundStyle(Theme.accent)
                    .clipShape(.rect(cornerRadius: Theme.Radius.chip))
                    .accessibilityLabel("Week of \(week.start.formatted(.dateTime.month(.abbreviated).day()))")
                    .accessibilityValue(week.rate.map { "\(Int(($0 * 100).rounded())) percent done" } ?? "Nothing due")
                }
                .chartYScale(domain: 0...100)
                .chartYAxis { AxisMarks(values: [0, 50, 100]) { AxisGridLine(); AxisValueLabel("\($0.as(Int.self) ?? 0)%") } }
                .frame(height: Theme.Size.chartHeight)
            }
            .card()
        }
    }
}
