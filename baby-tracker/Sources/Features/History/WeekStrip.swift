import SwiftUI

/// Seven day columns under the month, edge to edge. The chosen day is a filled teal column, today is
/// outlined, and days with entries get a dot. Swipe or use the arrows to move by a week.
struct WeekStrip: View {
    @Binding var selection: Date
    let marked: Set<Date>
    /// True above the 24-hour grid, which has a column of hour labels on the left.
    var alignsToGrid = false

    static func week(containing day: Date) -> [Date] {
        let calendar = Calendar.current
        let start = calendar.dateInterval(of: .weekOfYear, for: day)?.start ?? calendar.startOfDay(for: day)
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }

    var body: some View {
        let week = Self.week(containing: selection)
        let isLatestWeek = week.last.map { $0 >= Calendar.current.startOfDay(for: .now) } ?? true
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                Text(selection.formatted(.dateTime.month(.wide).year()))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .contentTransition(.opacity)
                Spacer()
                Button { shift(-7) } label: {
                    Label("Previous week", systemImage: "chevron.left")
                        .labelStyle(.iconOnly)
                        .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
                        .contentShape(.rect)
                }
                Button { shift(7) } label: {
                    Label("Next week", systemImage: "chevron.right")
                        .labelStyle(.iconOnly)
                        .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
                        .contentShape(.rect)
                }
                    .disabled(isLatestWeek)
            }
            .font(.footnote.weight(.semibold))
            .foregroundStyle(Theme.ink)
            .padding(.leading, Theme.Spacing.gutter)
            .padding(.trailing, Theme.Spacing.xs)

            HStack(spacing: 0) {
                // In grid mode the days sit over the grid's columns, after its hour labels.
                if alignsToGrid {
                    Color.clear.frame(width: WeekGrid.labelWidth)
                }
                ForEach(week, id: \.self) { day in
                    dayButton(day)
                }
            }
            .padding(.horizontal, alignsToGrid ? 0 : Theme.Spacing.xs)
            .animation(Motion.quick, value: selection)
            .gesture(
                DragGesture(minimumDistance: 30).onEnded { value in
                    if value.translation.width > 60 { shift(-7) }
                    if value.translation.width < -60, !isLatestWeek { shift(7) }
                }
            )
        }
        .background(Theme.surface)
        .overlay(alignment: .bottom) { Rectangle().fill(Theme.hairline).frame(height: 1) }
    }

    private func dayButton(_ day: Date) -> some View {
        let calendar = Calendar.current
        let isOn = calendar.isDate(day, inSameDayAs: selection)
        let isToday = calendar.isDateInToday(day)
        let isFuture = day > .now
        return Button {
            selection = day
        } label: {
            VStack(spacing: Theme.Spacing.xs) {
                Text(day.formatted(.dateTime.weekday(.short)))
                    .font(Theme.Typeface.micro.weight(.semibold))
                Text(day.formatted(.dateTime.day()))
                    .font(Theme.Typeface.headline.weight(.regular).monospacedDigit())
                Circle()
                    .fill(marked.contains(day) ? (isOn ? Theme.onAccent : Theme.apricot) : .clear)
                    .frame(width: 5, height: 5)
            }
            .foregroundStyle(isOn ? Theme.onAccent : Theme.ink)
            .frame(maxWidth: .infinity, minHeight: 72)
            .background(isOn ? Theme.accent : .clear)
            .overlay {
                if isToday && !isOn {
                    Rectangle().strokeBorder(Theme.accent, lineWidth: 1.5)
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .disabled(isFuture)
        .opacity(isFuture ? 0.35 : 1)
        .accessibilityLabel(day.formatted(date: .complete, time: .omitted))
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private func shift(_ days: Int) {
        let calendar = Calendar.current
        guard let moved = calendar.date(byAdding: .day, value: days, to: selection) else { return }
        selection = min(calendar.startOfDay(for: moved), calendar.startOfDay(for: .now))
    }
}
