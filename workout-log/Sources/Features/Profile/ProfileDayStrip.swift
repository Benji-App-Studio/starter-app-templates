import SwiftUI

/// Seven day dots with weekday initials: filled on days with a workout, ringed for today.
struct ProfileDayStrip: View {
    let days: [(day: Date, trained: Bool)]
    let tint: Color
    /// Goes to true for dots that light one after the other.
    var isLit = true

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            ForEach(Array(days.enumerated()), id: \.element.day) { index, item in
                let isOn = item.trained && isLit
                let isToday = DateMath.calendar.isDateInToday(item.day)
                VStack(spacing: Theme.Spacing.xxs) {
                    Text(item.day.formatted(.dateTime.weekday(.narrow)))
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                    Circle()
                        .fill(isOn ? tint : Theme.raised)
                        .frame(width: Theme.Size.profileDayDot, height: Theme.Size.profileDayDot)
                        .overlay {
                            Circle().strokeBorder(isToday ? Theme.ink : .clear, lineWidth: Theme.Size.selectBorder)
                        }
                        .overlay {
                            if isOn {
                                Image(systemName: "checkmark")
                                    .font(Theme.Icon.check)
                                    .foregroundStyle(Theme.onAccent)
                                    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                            }
                        }
                        .animation(Motion.light(index), value: isLit)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(item.day.formatted(.dateTime.weekday(.wide))), \(item.trained ? "trained" : "rest")")
            }
        }
    }
}
