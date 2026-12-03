import SwiftUI

/// A week, Monday to Sunday, with ‹ › to page back: each habit's met days as squares, the best day
/// marked with a medal, and four big numbers.
struct WeeklyReport: View {
    let habits: [Habit]

    @State private var weekOffset = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var monday: Date { DayMath.addDays(DayMath.monday(of: .now), weekOffset * 7) }
    private var days: [Date] { (0..<7).map { DayMath.addDays(monday, $0) } }

    var body: some View {
        let records = habits.map(\.record)
        let summaries = days.map { StreakMath.daySummary(records, on: $0) }
        let totalDone = summaries.reduce(0) { $0 + $1.done }
        let totalDue = summaries.reduce(0) { $0 + $1.scheduled }
        let bestIndex = summaries.indices.max { summaries[$0].done < summaries[$1].done }
        let bestStreak = habits.map { StreakMath.stats(for: $0.record, today: min(DayMath.addDays(monday, 6), .now)).currentStreak }.max() ?? 0

        VStack(spacing: Theme.Spacing.md) {
            rangePill
            VStack(spacing: Theme.Spacing.xs) {
                HStack(spacing: Theme.Spacing.xxs) {
                    Color.clear.frame(width: Theme.Size.tapTarget, height: 1)
                    ForEach(days, id: \.self) { day in
                        Text(Weekdays.letter(DayMath.weekday(day)))
                            .font(Theme.Typeface.micro)
                            .foregroundStyle(Theme.muted)
                            .frame(maxWidth: .infinity)
                    }
                }
                ForEach(habits) { habit in
                    let record = habit.record
                    HStack(spacing: Theme.Spacing.xxs) {
                        Image(habit.icon).resizable().scaledToFit()
                            .frame(width: Theme.Size.weekGridCell + Theme.Spacing.xxs, height: Theme.Size.weekGridCell + Theme.Spacing.xxs)
                            .frame(width: Theme.Size.tapTarget)
                            .accessibilityLabel(habit.name)
                        ForEach(days, id: \.self) { day in
                            RoundedRectangle(cornerRadius: Theme.Radius.chip / 2)
                                .fill(fill(record, day, habit.color))
                                .frame(height: Theme.Size.weekGridCell)
                                .frame(maxWidth: .infinity)
                        }
                    }
                }
                HStack(spacing: Theme.Spacing.xxs) {
                    Text("Best")
                        .font(Theme.Typeface.micro)
                        .foregroundStyle(Theme.secondary)
                        .frame(width: Theme.Size.tapTarget)
                    ForEach(days.indices, id: \.self) { index in
                        Image(systemName: "medal.fill")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.gold)
                            .opacity(index == bestIndex && summaries[index].done > 0 ? 1 : 0)
                            .frame(maxWidth: .infinity)
                    }
                }
            }
            .card()
            HStack {
                BigNumber(value: totalDue == 0 ? "0%" : "\(Int((Double(totalDone) / Double(totalDue) * 100).rounded()))%", label: "Met")
                BigNumber(value: bestIndex.map { summaries[$0].done > 0 ? Weekdays.short(DayMath.weekday(days[$0])) : "–" } ?? "–", label: "Best day")
                BigNumber(value: "\(totalDone)", label: "Total done")
                BigNumber(value: "\(bestStreak)d", label: "Best streak")
            }
            .card()
        }
        // Paging a week: the squares change colour and the numbers roll; no haptic, it is navigation.
        .animation(Motion.unlessReduced(Motion.quick, reduceMotion), value: weekOffset)
    }

    private var rangePill: some View {
        HStack {
            Button { weekOffset -= 1 } label: {
                Image(systemName: "chevron.left").frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget).contentShape(.rect)
            }
            .accessibilityLabel("Previous week")
            Spacer()
            Text("\(monday.formatted(.dateTime.month(.twoDigits).day(.twoDigits))) ~ \(DayMath.addDays(monday, 6).formatted(.dateTime.month(.twoDigits).day(.twoDigits)))")
                .font(Theme.Typeface.label)
                .monospacedDigit()
                .contentTransition(.numericText(value: Double(weekOffset)))
            Spacer()
            Button { weekOffset += 1 } label: {
                Image(systemName: "chevron.right").frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget).contentShape(.rect)
            }
            .accessibilityLabel("Next week")
            .disabled(weekOffset >= 0)
        }
        .foregroundStyle(Theme.ink)
        .buttonStyle(PressStyle())
        .background(Theme.surface, in: .capsule)
    }

    private func fill(_ record: HabitRecord, _ day: Date, _ color: HabitColor) -> Color {
        guard DayMath.daysBetween(day, .now) >= 0, StreakMath.isScheduled(record, on: day) else { return Theme.sunken }
        return StreakMath.isDone(record, on: day) ? color.solid : color.tint
    }
}
