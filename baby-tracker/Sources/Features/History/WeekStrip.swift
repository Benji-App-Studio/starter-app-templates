import SwiftUI

/// Seven days with arrows to move by a week. The chosen day is a filled teal circle; days with entries get a dot.
struct WeekStrip: View {
    @Binding var selection: Date
    let marked: Set<Date>

    static func week(containing day: Date) -> [Date] {
        let calendar = Calendar.current
        let start = calendar.dateInterval(of: .weekOfYear, for: day)?.start ?? calendar.startOfDay(for: day)
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }

    var body: some View {
        let week = Self.week(containing: selection)
        VStack(spacing: Theme.Spacing.sm) {
            HStack {
                Button("Previous week", systemImage: "chevron.left") { shift(-7) }
                    .labelStyle(.iconOnly)
                    .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
                Spacer()
                Text(selection.formatted(.dateTime.month(.wide).year()))
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Button("Next week", systemImage: "chevron.right") { shift(7) }
                    .labelStyle(.iconOnly)
                    .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
                    .disabled(week.last.map { $0 >= Calendar.current.startOfDay(for: .now) } ?? true)
            }
            .foregroundStyle(Theme.ink)
            HStack(spacing: 0) {
                ForEach(week, id: \.self) { day in
                    let isOn = Calendar.current.isDate(day, inSameDayAs: selection)
                    let isFuture = day > .now
                    Button {
                        selection = day
                    } label: {
                        VStack(spacing: Theme.Spacing.xxs) {
                            Text(day.formatted(.dateTime.weekday(.narrow)))
                                .font(Theme.Typeface.micro)
                                .foregroundStyle(Theme.secondary)
                            Text(day.formatted(.dateTime.day()))
                                .font(Theme.Typeface.headline.monospacedDigit())
                                .foregroundStyle(isOn ? Theme.onAccent : Theme.ink)
                                .frame(width: 38, height: 38)
                                .background(isOn ? Theme.accent : .clear, in: .circle)
                                .overlay {
                                    if Calendar.current.isDateInToday(day) && !isOn {
                                        Circle().strokeBorder(Theme.accent, lineWidth: 1.5)
                                    }
                                }
                            Circle()
                                .fill(marked.contains(day) ? Theme.apricot : .clear)
                                .frame(width: 5, height: 5)
                        }
                        .frame(maxWidth: .infinity, minHeight: 70)
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .disabled(isFuture)
                    .opacity(isFuture ? 0.35 : 1)
                    .accessibilityLabel(day.formatted(date: .complete, time: .omitted))
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
            .animation(Motion.quick, value: selection)
        }
        .padding(.vertical, Theme.Spacing.xs)
        .cardSurface()
    }

    private func shift(_ days: Int) {
        let calendar = Calendar.current
        guard let moved = calendar.date(byAdding: .day, value: days, to: selection) else { return }
        selection = min(calendar.startOfDay(for: moved), calendar.startOfDay(for: .now))
    }
}
