import SwiftUI

/// Repeat days: three presets, then the seven days as round keys, Monday first.
struct RepeatPicker: View {
    @Binding var days: Set<Int>

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(DayPreset.all) { preset in
                    let isSelected = days == preset.days
                    Button(preset.label) { days = preset.days }
                        .font(Theme.Typeface.captionStrong)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .foregroundStyle(isSelected ? Theme.accent : Theme.ink)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .frame(minHeight: Theme.Size.tapTarget)
                        .background(isSelected ? Theme.accentTint : Theme.sunken, in: .capsule)
                        .overlay {
                            Capsule().strokeBorder(isSelected ? Theme.accent : .clear, lineWidth: Theme.Line.mark)
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityAddTraits(isSelected ? .isSelected : [])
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
