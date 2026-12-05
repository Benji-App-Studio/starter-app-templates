import SwiftUI

/// One month of tappable day circles: an empty ring for a normal day, a pink circle with a white
/// check for a period day. Future days are dimmed and can't be tapped; today is labelled.
struct PeriodMonthGrid: View {
    let month: Date
    let days: Set<Date>
    let onTap: (Date) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text(month.formatted(.dateTime.month(.wide).year()))
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            LazyVGrid(columns: columns, spacing: Theme.Spacing.xs) {
                ForEach(Array(DayKey.grid(for: month).enumerated()), id: \.offset) { _, day in
                    if let day {
                        cell(day)
                    } else {
                        Color.clear.frame(height: Theme.Size.dayCell + 14)
                    }
                }
            }
        }
    }

    private func cell(_ day: Date) -> some View {
        let isOn = days.contains(day)
        let isFuture = day > DayKey.of(.now)
        let isToday = DayKey.isSameDay(day, .now)
        return Button {
            onTap(day)
        } label: {
            VStack(spacing: 2) {
                Text(day.formatted(.dateTime.day()))
                    .font(Theme.Typeface.caption.weight(isToday ? .bold : .regular))
                    .foregroundStyle(Theme.ink)
                ZStack {
                    Circle()
                        .strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.selected)
                        .opacity(isOn ? 0 : 1)
                    Circle().fill(Theme.accent).opacity(isOn ? 1 : 0)
                    Image(systemName: "checkmark")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(Theme.onAccent)
                        .opacity(isOn ? 1 : 0)
                }
                .frame(width: 24, height: 24)
                Text(isToday ? "TODAY" : " ")
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(Theme.accent)
            }
            .frame(maxWidth: .infinity, minHeight: Theme.Size.dayCell + 14)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .disabled(isFuture)
        .animation(Motion.quick, value: isOn)
        .accessibilityLabel(day.formatted(.dateTime.weekday(.wide).month(.wide).day()))
        .accessibilityValue(isOn ? "Period day" : "")
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
