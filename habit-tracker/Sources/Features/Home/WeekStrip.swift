import SwiftUI

/// The last seven days, today last: weekday letter over a dashed circle with the date. A day where
/// every habit was met gets a pink ring; today carries a sparkle; the chosen day is filled.
struct WeekStrip: View {
    @Binding var selection: Date
    let habits: [Habit]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// The filled circle slides from the old day to the new one.
    @Namespace private var selectionDot

    private var days: [Date] {
        let today = DayMath.startOfDay(.now)
        return (0..<7).reversed().map { DayMath.addDays(today, -$0) }
    }

    var body: some View {
        let records = habits.map(\.record)
        HStack(spacing: 0) {
            ForEach(days, id: \.self) { day in
                let summary = StreakMath.daySummary(records, on: day)
                dayButton(day, allDone: summary.scheduled > 0 && summary.done == summary.scheduled)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.bottom, Theme.Spacing.xs)
        // Only the strip animates; the cards below swap at once.
        .animation(Motion.quick, value: selection)
        .sensoryFeedback(.selection, trigger: selection)
    }

    private func dayButton(_ day: Date, allDone: Bool) -> some View {
        let isSelected = DayMath.daysBetween(day, selection) == 0
        let isToday = DayMath.daysBetween(day, .now) == 0
        return Button { selection = day } label: {
            VStack(spacing: Theme.Spacing.xxs) {
                Text(Weekdays.short(DayMath.weekday(day)).prefix(2))
                    .font(Theme.Typeface.micro)
                    .foregroundStyle(isSelected ? Theme.accent : Theme.muted)
                Text(day.formatted(.dateTime.day()))
                    .font(Theme.Typeface.captionStrong)
                    .monospacedDigit()
                    .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
                    .frame(width: Theme.Size.dayCircle, height: Theme.Size.dayCircle)
                    .background {
                        ZStack {
                            if allDone {
                                Circle().stroke(Theme.accent, lineWidth: Theme.Line.selection)
                            } else {
                                Circle().stroke(Theme.muted.opacity(0.5), style: StrokeStyle(lineWidth: Theme.Line.hairline, dash: Theme.Line.dash))
                            }
                            if isSelected {
                                // With Reduce Motion the circle fades between days instead of sliding.
                                if reduceMotion {
                                    Circle().fill(Theme.accent).transition(.opacity)
                                } else {
                                    Circle().fill(Theme.accent).matchedGeometryEffect(id: "selected", in: selectionDot)
                                }
                            }
                        }
                    }
                    .overlay(alignment: .topTrailing) {
                        if isToday {
                            Image("sparkle")
                                .resizable()
                                .frame(width: Theme.Spacing.md, height: Theme.Spacing.md)
                                .offset(x: Theme.Spacing.xxs, y: -Theme.Spacing.xxs)
                        }
                    }
            }
            .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
            .contentShape(.rect)
            .accessibilityElement(children: .ignore)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(day.formatted(date: .complete, time: .omitted))
        .accessibilityValue(allDone ? "All habits met" : "")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
