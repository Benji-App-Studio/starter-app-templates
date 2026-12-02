import SwiftUI

/// Repeat days: three presets, then the seven days as round keys, Monday first.
struct RepeatPicker: View {
    @Binding var days: Set<Int>

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            // The three presets in a row, or stacked when large text would not fit them.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Theme.Spacing.xs) {
                    DayPresetButtons(days: $days)
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    DayPresetButtons(days: $days)
                }
            }

            HStack(spacing: 0) {
                ForEach(Weekdays.weekOrder, id: \.self) { day in
                    let isSelected = days.contains(day)
                    Button {
                        toggle(day)
                    } label: {
                        Text(Weekdays.letter(day))
                            .font(Theme.Typeface.label)
                            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                            .foregroundStyle(isSelected ? Theme.onAccent : Theme.secondary)
                            .frame(width: Theme.Size.dayKey, height: Theme.Size.dayKey)
                            .background(isSelected ? Theme.accent : Theme.sunken, in: .circle)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                            .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel(Weekdays.full(day))
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
        .animation(Motion.quick, value: days)
        .sensoryFeedback(.selection, trigger: days)
    }

    private func toggle(_ day: Int) {
        if days.contains(day) {
            days.remove(day)
        } else {
            days.insert(day)
        }
    }
}
