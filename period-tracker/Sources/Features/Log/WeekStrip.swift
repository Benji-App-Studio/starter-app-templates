import SwiftUI

/// The seven days up to and around the chosen one, as weekday and date. Future days can't be picked.
struct WeekStrip: View {
    @Binding var selected: Date

    private var days: [Date] {
        let today = DayKey.of(.now)
        let end = min(DayKey.add(3, to: selected), today)
        return (0..<7).reversed().map { DayKey.add(-$0, to: end) }
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            ForEach(days, id: \.self) { day in
                let isOn = DayKey.isSameDay(day, selected)
                Button {
                    selected = day
                } label: {
                    VStack(spacing: Theme.Spacing.xxs) {
                        Text(day.formatted(.dateTime.weekday(.narrow)))
                            .font(Theme.Typeface.small)
                            .foregroundStyle(isOn ? Theme.onAccent : Theme.muted)
                        Text(day.formatted(.dateTime.day()))
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(isOn ? Theme.onAccent : Theme.ink)
                    }
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                    .background(isOn ? Theme.accent : Theme.surface, in: .rect(cornerRadius: Theme.Radius.small))
                }
                .buttonStyle(PressStyle())
                .animation(Motion.quick, value: isOn)
                .accessibilityLabel(day.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .padding(.top, Theme.Spacing.xs)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .sensoryFeedback(.selection, trigger: selected)
    }
}
