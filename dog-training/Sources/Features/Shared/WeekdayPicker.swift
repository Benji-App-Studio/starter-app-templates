import SwiftUI

/// Seven round day buttons, Monday or Sunday first as the locale prefers. One day always stays on.
struct WeekdayPicker: View {
    @Binding var selection: Set<Int>

    private var ordered: [Int] {
        let first = Calendar.current.firstWeekday
        return (0..<7).map { (first - 1 + $0) % 7 + 1 }
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            ForEach(ordered, id: \.self) { day in
                let isOn = selection.contains(day)
                Button {
                    if !isOn { selection.insert(day) } else if selection.count > 1 { selection.remove(day) }
                } label: {
                    Text(Calendar.current.veryShortWeekdaySymbols[day - 1])
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(isOn ? Theme.onAccent : Theme.ink)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                        .background(isOn ? Theme.accent : Theme.well, in: .circle)
                        .contentShape(.rect)
                        .animation(Motion.quick, value: isOn)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(Calendar.current.weekdaySymbols[day - 1])
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .sensoryFeedback(.selection, trigger: selection)
    }
}
