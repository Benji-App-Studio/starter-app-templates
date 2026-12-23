import SwiftUI

/// Seven days with arrows to move a week: the weekday over the date in a circle, filled dark for
/// the chosen day and ringed for today, with a dot under days that have events.
struct WeekStrip: View {
    @Binding var selection: Date
    let marked: Set<Date>

    private var days: [Date] {
        let calendar = Calendar.current
        let start = calendar.dateInterval(of: .weekOfYear, for: selection)?.start ?? selection
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            HStack {
                arrow("chevron.left", label: "Previous week", by: -7)
                Spacer()
                Text(selection.formatted(.dateTime.month(.wide).year()))
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Spacer()
                arrow("chevron.right", label: "Next week", by: 7)
            }
            HStack(spacing: Theme.Spacing.xxs) {
                ForEach(days, id: \.self) { day in
                    let isOn = Calendar.current.isDate(day, inSameDayAs: selection)
                    let isToday = Calendar.current.isDateInToday(day)
                    Button { selection = Calendar.current.startOfDay(for: day) } label: {
                        VStack(spacing: Theme.Spacing.xs) {
                            Text(day.formatted(.dateTime.weekday(.narrow)))
                                .font(Theme.Typeface.small)
                                .foregroundStyle(Theme.muted)
                            Text(day.formatted(.dateTime.day()))
                                .font(Theme.Typeface.headline.monospacedDigit())
                                .foregroundStyle(isOn ? Theme.background : Theme.ink)
                                .frame(width: Theme.Size.dayDisc, height: Theme.Size.dayDisc)
                                .background(isOn ? Theme.ink : .clear, in: .circle)
                                .overlay {
                                    if isToday && !isOn {
                                        Circle().strokeBorder(Theme.outline, lineWidth: Theme.Stroke.selected)
                                    }
                                }
                            Circle()
                                .fill(Theme.accent)
                                .frame(width: 5, height: 5)
                                .opacity(marked.contains(Calendar.current.startOfDay(for: day)) ? 1 : 0)
                        }
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                        .contentShape(.rect)
                        .animation(Motion.quick, value: isOn)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel(day.formatted(date: .complete, time: .omitted))
                    .accessibilityValue(marked.contains(Calendar.current.startOfDay(for: day)) ? "Has events" : "")
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }

    private func arrow(_ symbol: String, label: String, by days: Int) -> some View {
        Button {
            selection = Calendar.current.date(byAdding: .day, value: days, to: selection) ?? selection
        } label: {
            Image(systemName: symbol)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}
