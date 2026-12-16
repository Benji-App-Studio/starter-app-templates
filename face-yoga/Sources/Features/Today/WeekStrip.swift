import SwiftUI

/// The seven days of the selected week. Days after today cannot be picked; a dot marks days that
/// have a routine, a diary log or a photo. `WeekArrows` moves a week at a time.
struct WeekStrip: View {
    @Binding var selected: Date
    let marked: Set<Date>

    private let calendar = Calendar.current
    private var today: Date { calendar.startOfDay(for: .now) }
    private var days: [Date] {
        guard let week = calendar.dateInterval(of: .weekOfYear, for: selected) else { return [] }
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: week.start) }
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(days, id: \.self) { day in
                let isSelected = day == selected
                Button { selected = day } label: {
                    VStack(spacing: Theme.Spacing.xxs) {
                        // The picked day grows, as in the reference, so the strip reads at a glance.
                        Text(day, format: .dateTime.day())
                            .font(isSelected ? Theme.Typeface.title3.weight(.bold) : Theme.Typeface.headline)
                            .foregroundStyle(isSelected ? Theme.accent : (day > today ? Theme.muted : Theme.ink))
                            .monospacedDigit()
                        Text(day, format: .dateTime.weekday(.abbreviated))
                            .font(.caption2)
                            .foregroundStyle(isSelected ? Theme.accent : Theme.muted)
                        Circle()
                            .fill(marked.contains(day) ? Theme.accent : .clear)
                            .frame(width: 5, height: 5)
                    }
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.weekDay)
                    .background(isSelected ? Theme.surface : .clear, in: .rect(cornerRadius: Theme.Radius.small))
                    .shadow(color: isSelected ? Theme.ink.opacity(0.06) : .clear, radius: 6, y: 2)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .disabled(day > today)
                .accessibilityLabel(day.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                .accessibilityValue(marked.contains(day) ? "Has entries" : "")
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .animation(Motion.quick, value: selected)
        .sensoryFeedback(.selection, trigger: selected)
    }
}
