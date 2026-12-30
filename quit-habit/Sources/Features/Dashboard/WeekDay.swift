import SwiftUI

struct WeekDay: View {
    let date: Date
    let checkIn: CheckIn?

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text(date, format: .dateTime.weekday(.narrow))
                .font(Theme.Typeface.small)
                .foregroundStyle(isToday ? Theme.accentInk : Theme.secondary)
            ZStack {
                Circle()
                    .fill(checkIn == nil ? Theme.sunken : Theme.sun.opacity(0.25))
                if let checkIn {
                    if let art = checkIn.emotionValue?.art {
                        art.image.resizable().scaledToFit().padding(Theme.Spacing.xxs)
                    } else {
                        Image(systemName: "checkmark").font(.footnote.weight(.bold)).foregroundStyle(Theme.onSun)
                    }
                }
            }
            .frame(width: Theme.Size.weekDot, height: Theme.Size.weekDot)
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .overlay {
                if isToday { Circle().strokeBorder(Theme.accent, lineWidth: Theme.Stroke.selected) }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(date, format: .dateTime.weekday(.wide)))
        .accessibilityValue(checkIn == nil ? "No check-in" : (checkIn?.emotionValue?.title ?? "Checked in"))
    }

    private var isToday: Bool { Calendar.current.isDateInToday(date) }
}
