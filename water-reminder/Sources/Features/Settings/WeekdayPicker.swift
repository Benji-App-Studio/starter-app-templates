import SwiftUI

/// Seven round day buttons with short day names; filled ones get reminders. At least one day stays on.
struct WeekdayPicker: View {
    @Binding var days: Set<Int>
    let hapticsOn: Bool

    private var symbols: [String] { Calendar.current.shortStandaloneWeekdaySymbols }
    private var order: [Int] {
        let first = Calendar.current.firstWeekday
        return (0..<7).map { (first - 1 + $0) % 7 + 1 }
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            ForEach(order, id: \.self) { day in
                let on = days.contains(day)
                Button {
                    if on, days.count > 1 { days.remove(day) } else { days.insert(day) }
                } label: {
                    Text(symbols[day - 1])
                        .font(Theme.Typeface.caption.weight(.bold))
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Scale.line)
                        .foregroundStyle(on ? .white : Theme.secondary)
                        .frame(maxWidth: .infinity)
                        .frame(height: Theme.Size.dayCell)
                        .background(on ? Theme.accent : Theme.surface, in: .circle)
                        .contentShape(.circle)
                        .animation(Motion.quick, value: on)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(Calendar.current.standaloneWeekdaySymbols[day - 1])
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .haptic(.selection, trigger: days, enabled: hapticsOn)
    }
}
