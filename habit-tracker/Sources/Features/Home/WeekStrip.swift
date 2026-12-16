import SwiftUI

/// The last seven days, today last: weekday letters over a hollow ring with the date. Each ring's
/// rose arc shows that day's share of habits met; the chosen day sits in a soft white capsule.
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
                dayButton(day, share: summary.scheduled == 0 ? 0 : Double(summary.done) / Double(summary.scheduled))
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.bottom, Theme.Spacing.xs)
        // Only the strip animates; the cards below swap at once.
        .animation(Motion.quick, value: selection)
        .sensoryFeedback(.selection, trigger: selection)
    }

    private func dayButton(_ day: Date, share: Double) -> some View {
        let isSelected = DayMath.daysBetween(day, selection) == 0
        let isToday = DayMath.daysBetween(day, .now) == 0
        return Button { selection = day } label: {
            VStack(spacing: Theme.Spacing.xs) {
                Text(Weekdays.short(DayMath.weekday(day)).prefix(2))
                    .font(Theme.Typeface.captionStrong)
                    .foregroundStyle(isSelected ? Theme.ink : Theme.secondary)
                Text(day.formatted(.dateTime.day()))
                    .font(Theme.Typeface.captionStrong)
                    .monospacedDigit()
                    .foregroundStyle(isSelected || isToday ? Theme.ink : Theme.muted)
                    .frame(width: Theme.Size.dayCircle, height: Theme.Size.dayCircle)
                    .background {
                        ZStack {
                            Circle().stroke(Theme.accentSoft.opacity(0.6), lineWidth: Theme.Size.dayRing)
                            Circle()
                                .trim(from: 0, to: share)
                                .stroke(Theme.accent, style: StrokeStyle(lineWidth: Theme.Size.dayRing, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                        }
                    }
            }
            .padding(.vertical, Theme.Spacing.xs)
            .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
            .background {
                // The chosen day sits in a soft capsule that slides between days (or fades, with Reduce Motion).
                if isSelected {
                    let capsule = Capsule()
                        .fill(Theme.surface)
                        .overlay(Capsule().stroke(Theme.accentSoft, lineWidth: Theme.Line.hairline))
                        .shadow(color: Theme.shadow, radius: 6, y: 2)
                    if reduceMotion {
                        capsule.transition(.opacity)
                    } else {
                        capsule.matchedGeometryEffect(id: "selected", in: selectionDot)
                    }
                }
            }
            .contentShape(.rect)
            .accessibilityElement(children: .ignore)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(day.formatted(date: .complete, time: .omitted))
        .accessibilityValue(share >= 1 ? "All habits met" : "\(Int((share * 100).rounded())) percent done")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
