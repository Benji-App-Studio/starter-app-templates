import SwiftUI

/// Seven day chips, Monday first where the calendar says so. Used for workout days.
struct WeekdayChips: View {
    @Binding var days: Set<Int>
    @Environment(\.dynamicTypeSize) private var typeSize

    private var ordered: [Int] {
        let first = Calendar.current.firstWeekday
        return (0..<7).map { (first - 1 + $0) % 7 + 1 }
    }

    var body: some View {
        let columns = typeSize.isAccessibilitySize
            ? [GridItem(.adaptive(minimum: 120), spacing: Theme.Spacing.xs)]
            : Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: 7)
        LazyVGrid(columns: columns, spacing: Theme.Spacing.xs) {
            ForEach(ordered, id: \.self) { weekday in
                chip(weekday)
            }
        }
        .sensoryFeedback(.selection, trigger: days)
    }

    private func chip(_ weekday: Int) -> some View {
        let isOn = days.contains(weekday)
        let symbols = typeSize.isAccessibilitySize ? Calendar.current.weekdaySymbols : Calendar.current.veryShortWeekdaySymbols
        return Button {
            if isOn {
                if days.count > 1 { days.remove(weekday) }
            } else {
                days.insert(weekday)
            }
        } label: {
            Text(symbols[weekday - 1])
                .font(Theme.Typeface.headline)
                .foregroundStyle(isOn ? Theme.onAccent : Theme.ink)
                .frame(maxWidth: .infinity, minHeight: 48)
                .background(isOn ? Theme.accent : Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.control)
                        .strokeBorder(isOn ? Color.clear : Theme.hairline)
                }
                .animation(Motion.quick, value: isOn)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(Calendar.current.weekdaySymbols[weekday - 1])
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
