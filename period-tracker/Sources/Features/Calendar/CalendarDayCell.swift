import SwiftUI

/// One day on the calendar. Logged period: solid pink. Predicted period: dashed pink ring. Fertile:
/// soft orange. Ovulation: orange ring. Today is bold with "Today" under it; the chosen day gets an
/// ink ring. A dot marks days with symptoms, moods or notes.
struct CalendarDayCell: View {
    let day: Date
    let info: DayInfo
    let hasDetails: Bool
    let showsFertility: Bool
    let isSelected: Bool
    let action: () -> Void

    private var isToday: Bool { DayKey.isSameDay(day, .now) }
    private var fertile: Bool { showsFertility && info.isFertile }
    private var ovulation: Bool { showsFertility && info.isOvulation }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 2) {
                ZStack {
                    if info.isLoggedPeriod {
                        Circle().fill(Theme.Phase.period)
                    } else if info.isPredictedPeriod {
                        Circle().strokeBorder(Theme.Phase.period, style: StrokeStyle(lineWidth: 1.5, dash: [3, 3]))
                    } else if fertile {
                        Circle().fill(Theme.Phase.fertileSoft)
                    }
                    if ovulation {
                        Circle().strokeBorder(Theme.Phase.ovulation, lineWidth: Theme.Stroke.selected)
                    }
                    Circle()
                        .strokeBorder(Theme.ink, lineWidth: Theme.Stroke.selected)
                        .padding(-3)
                        .opacity(isSelected ? 1 : 0)
                    Text(day.formatted(.dateTime.day()))
                        .font(Theme.Typeface.callout.weight(isToday ? .bold : .regular))
                        .foregroundStyle(numberColor)
                }
                .frame(width: 34, height: 34)
                Circle()
                    .fill(isToday ? Theme.accent : Theme.violet)
                    .frame(width: 5, height: 5)
                    .opacity(hasDetails || isToday ? 1 : 0)
            }
            .frame(maxWidth: .infinity, minHeight: Theme.Size.dayCell + 8)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .animation(Motion.quick, value: info.isLoggedPeriod)
        .accessibilityLabel(day.formatted(.dateTime.weekday(.wide).month(.wide).day()))
        .accessibilityValue(accessibilityValue)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var numberColor: Color {
        if info.isLoggedPeriod { return Theme.onAccent }
        if info.isPredictedPeriod { return Theme.Phase.period }
        if ovulation || fertile { return Theme.Phase.ovulation }
        return Theme.ink
    }

    private var accessibilityValue: String {
        var parts: [String] = []
        if isToday { parts.append("Today") }
        if info.isLoggedPeriod { parts.append("Period") }
        if info.isPredictedPeriod { parts.append("Predicted period") }
        if ovulation { parts.append("Ovulation") } else if fertile { parts.append("Fertile") }
        if hasDetails { parts.append("Has notes") }
        return parts.joined(separator: ", ")
    }
}
