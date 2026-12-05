import SwiftUI

/// Seven round day buttons, Sunday to Saturday. Tapping a day adds or removes it.
struct WeekdayPicker: View {
    @Binding var weekdays: Set<Int>

    private let letters = Calendar.current.veryShortWeekdaySymbols
    private let names = Calendar.current.weekdaySymbols

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            ForEach(1...7, id: \.self) { day in
                let isOn = weekdays.contains(day)
                Button {
                    if isOn { weekdays.remove(day) } else { weekdays.insert(day) }
                } label: {
                    Text(letters[day - 1])
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(isOn ? Theme.onAccent : Theme.muted)
                        .frame(maxWidth: Theme.Size.dayDot)
                        .aspectRatio(1, contentMode: .fit)
                        .background(isOn ? Theme.accent : Theme.well, in: .circle)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                        .contentShape(.rect)
                        .animation(Motion.quick, value: isOn)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(names[day - 1])
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .sensoryFeedback(.selection, trigger: weekdays)
    }
}
