import SwiftUI

/// Seven days with arrows (or a swipe) to move a week: the weekday over the date, a dark disc that slides to
/// the chosen day, a ring on today, and a dot under days that have events.
struct WeekStrip: View {
    @Binding var selection: Date
    let forward: Bool
    let marked: (Date) -> Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var disc

    private var start: Date { Calendar.current.dateInterval(of: .weekOfYear, for: selection)?.start ?? selection }

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            HStack {
                arrow("chevron.left", label: "Previous week", by: -7)
                Spacer()
                Text(selection.formatted(.dateTime.month(.wide).year()))
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.interpolate)
                Spacer()
                arrow("chevron.right", label: "Next week", by: 7)
            }
            ZStack {
                week
                    .id(start)
                    .transition(TimeSlide(forward: forward))
            }
            .contentShape(.rect)
            .simultaneousGesture(DragGesture(minimumDistance: 24).onEnded { value in
                guard abs(value.translation.width) > abs(value.translation.height) * 1.5, abs(value.translation.width) > 40 else { return }
                move(by: value.translation.width < 0 ? 7 : -7)
            })
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.vertical, Theme.Spacing.xs)
        .background(Theme.surface)
        .clipShape(.rect(cornerRadius: Theme.Radius.card))
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .sensoryFeedback(.selection, trigger: selection)
    }

    private var week: some View {
        HStack(spacing: 0) {
            ForEach(0..<7, id: \.self) { offset in
                if let day = Calendar.current.date(byAdding: .day, value: offset, to: start) { cell(day) }
            }
        }
    }

    private func cell(_ day: Date) -> some View {
        let isOn = Calendar.current.isDate(day, inSameDayAs: selection)
        let hasEvents = marked(day)
        return Button { selection = Calendar.current.startOfDay(for: day) } label: {
            VStack(spacing: Theme.Spacing.xxs) {
                Text(day.formatted(.dateTime.weekday(.narrow)))
                    .font(Theme.Typeface.small)
                    .foregroundStyle(Theme.muted)
                Text(day.formatted(.dateTime.day()))
                    .font(Theme.Typeface.headline.monospacedDigit())
                    .foregroundStyle(isOn ? Theme.background : Theme.ink)
                    .frame(width: Theme.Size.dayDisc, height: Theme.Size.dayDisc)
                    .background {
                        if isOn {
                            Circle().fill(Theme.ink)
                                .matchedGeometryEffect(id: reduceMotion ? "\(day)" : "disc", in: disc)
                        } else if Calendar.current.isDateInToday(day) {
                            Circle().strokeBorder(Theme.accent, lineWidth: Theme.Stroke.selected)
                        }
                    }
                Circle()
                    .fill(Theme.accent)
                    .frame(width: 5, height: 5)
                    .opacity(hasEvents ? 1 : 0)
            }
            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(day.formatted(date: .complete, time: .omitted))
        .accessibilityValue(hasEvents ? "Has events" : "")
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private func arrow(_ symbol: String, label: String, by days: Int) -> some View {
        Button { move(by: days) } label: {
            Image(systemName: symbol)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }

    private func move(by days: Int) {
        selection = Calendar.current.date(byAdding: .day, value: days, to: selection) ?? selection
    }
}
