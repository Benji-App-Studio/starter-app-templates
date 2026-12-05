import SwiftUI

/// Sunday to Saturday of the selected week, with arrows to move a week at a time. Days after
/// today cannot be picked; a dot marks days that have a routine, a diary log or a photo.
struct WeekStrip: View {
    @Binding var selected: Date
    let marked: Set<Date>

    private let calendar = Calendar.current
    private var today: Date { calendar.startOfDay(for: .now) }
    private var days: [Date] {
        guard let week = calendar.dateInterval(of: .weekOfYear, for: selected) else { return [] }
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: week.start) }
    }
    private var isCurrentWeek: Bool { calendar.isDate(selected, equalTo: today, toGranularity: .weekOfYear) }

    var body: some View {
        HStack(spacing: 0) {
            arrow("chevron.left", "Previous week") { shift(-7) }
            ForEach(days, id: \.self) { day in
                let isSelected = day == selected
                Button { selected = day } label: {
                    VStack(spacing: Theme.Spacing.xxs) {
                        Text(day, format: .dateTime.day())
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(isSelected ? Theme.accent : Theme.ink)
                        Text(day, format: .dateTime.weekday(.abbreviated))
                            .font(.caption2)
                            .foregroundStyle(Theme.muted)
                        Circle()
                            .fill(marked.contains(day) ? Theme.accent : .clear)
                            .frame(width: 5, height: 5)
                    }
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget + Theme.Spacing.md)
                    .background(isSelected ? Theme.surface : .clear, in: .rect(cornerRadius: Theme.Radius.small))
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .disabled(day > today)
                .accessibilityLabel(day.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                .accessibilityValue(marked.contains(day) ? "Has entries" : "")
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
            arrow("chevron.right", "Next week") { shift(7) }
                .disabled(isCurrentWeek)
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .animation(Motion.quick, value: selected)
        .sensoryFeedback(.selection, trigger: selected)
    }

    private func arrow(_ symbol: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.muted)
                .frame(width: 28, height: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }

    /// Moves a week, landing on today rather than a future day.
    private func shift(_ value: Int) {
        guard let moved = calendar.date(byAdding: .day, value: value, to: selected) else { return }
        selected = min(moved, today)
    }
}
