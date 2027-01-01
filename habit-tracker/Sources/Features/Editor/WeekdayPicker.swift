import SwiftUI

/// Seven dots, one for each weekday; full ones are due.
struct WeekdayPicker: View {
    @Binding var days: Set<Int>
    let ink: HabitColor

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Weekdays.weekOrder, id: \.self) { day in
                let isOn = days.contains(day)
                Button { days.formSymmetricDifference([day]) } label: {
                    Text(Weekdays.letter(day))
                        .font(Theme.Typeface.label)
                        .foregroundStyle(isOn ? ink.onInk : Theme.ink)
                        .frame(width: 40, height: 40)
                        .background {
                            Circle().fill(Theme.sunken)
                            Circle().fill(ink.ink).scaleEffect(isOn ? 1 : 0.2).opacity(isOn ? 1 : 0)
                        }
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle(depth: 0.88))
                .accessibilityLabel(Weekdays.full(day))
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .animation(Motion.quick, value: days)
        .sensoryFeedback(.selection, trigger: days)
    }
}
