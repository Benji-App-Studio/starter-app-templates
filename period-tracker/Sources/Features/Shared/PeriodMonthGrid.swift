import SwiftUI

/// One month of tappable day circles: an empty ring for a normal day, a pink circle with a white
/// check for a period day, numbered by its day of the period. Period dates turn pink; today is
/// labelled above its date. Future days are dimmed and can't be tapped.
struct PeriodMonthGrid: View {
    let month: Date
    let days: Set<Date>
    let onTap: (Date) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            VStack(spacing: Theme.Spacing.xxs) {
                Text(month.formatted(.dateTime.month(.wide).year()))
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.ink)
                Capsule()
                    .fill(Theme.accent)
                    .frame(width: Theme.Size.monthMark, height: Theme.Stroke.chart)
                    .accessibilityHidden(true)
            }
            .padding(.top, Theme.Spacing.xs)
            LazyVGrid(columns: columns, spacing: Theme.Spacing.xs) {
                ForEach(Array(DayKey.grid(for: month).enumerated()), id: \.offset) { _, day in
                    if let day {
                        cell(day)
                    } else {
                        Color.clear.frame(height: Theme.Size.periodCell)
                    }
                }
            }
        }
    }

    /// Which day of its period a day is: 1 for the first, counting back over the days before it.
    private func periodDay(_ day: Date) -> Int? {
        guard days.contains(day) else { return nil }
        var count = 1
        var previous = DayKey.add(-1, to: day)
        while days.contains(previous) {
            count += 1
            previous = DayKey.add(-1, to: previous)
        }
        return count
    }

    private func cell(_ day: Date) -> some View {
        let index = periodDay(day)
        let isOn = index != nil
        let isFuture = day > DayKey.of(.now)
        let isToday = DayKey.isSameDay(day, .now)
        return Button {
            onTap(day)
        } label: {
            VStack(spacing: Theme.Spacing.xxs) {
                Text(isToday ? "TODAY" : " ")
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(Theme.muted)
                Text(day.formatted(.dateTime.day()))
                    .font(Theme.Typeface.body.weight(isToday ? .bold : .regular))
                    .foregroundStyle(isOn || isToday ? Theme.accent : Theme.ink)
                    .underline(isToday, color: Theme.accent)
                ZStack {
                    Circle()
                        .strokeBorder(Theme.muted.opacity(0.35), lineWidth: Theme.Stroke.selected)
                        .opacity(isOn ? 0 : 1)
                    Circle().fill(Theme.accent).opacity(isOn ? 1 : 0)
                    Image(systemName: "checkmark")
                        .font(.caption2.weight(.heavy))
                        .foregroundStyle(Theme.onAccent)
                        .opacity(isOn ? 1 : 0)
                }
                .frame(width: Theme.Size.periodCheck, height: Theme.Size.periodCheck)
                .overlay(alignment: .topLeading) {
                    if let index {
                        Text("\(index)")
                            .font(Theme.Typeface.badge)
                            .foregroundStyle(Theme.ink)
                            .offset(x: -Theme.Spacing.xs, y: -Theme.Spacing.xxs)
                    }
                }
            }
            .opacity(isFuture ? Theme.disabledOpacity : 1)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.periodCell)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .disabled(isFuture)
        .animation(Motion.quick, value: isOn)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityLabel(day.formatted(.dateTime.weekday(.wide).month(.wide).day()))
        .accessibilityValue(index.map { "Period day \($0)" } ?? "")
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
