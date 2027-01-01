import SwiftUI

/// Weeks to swipe through, this one last. Each day is a dot that grows with what was done. Dot stands
/// under the day that is open, and rolls to the one you tap.
struct WeekRow: View {
    /// 0 to 1 for a day, or nil when nothing was due.
    let share: (Day) -> Double?
    let today: Day
    @Binding var selected: Day

    /// Half a year back.
    private static let weeks = 26

    var body: some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 0) {
                ForEach(0..<Self.weeks, id: \.self) { index in
                    WeekOfDots(start: today.startOfWeek - (Self.weeks - 1 - index) * 7, share: share, today: today, selected: $selected)
                        .containerRelativeFrame(.horizontal)
                }
            }
        }
        .scrollTargetBehavior(.paging)
        .scrollIndicators(.hidden)
        .defaultScrollAnchor(.trailing)
        .scrollClipDisabled()
        .frame(height: 84)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }
}

private struct WeekOfDots: View {
    let start: Day
    let share: (Day) -> Double?
    let today: Day
    @Binding var selected: Day

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<7, id: \.self) { column(start + $0) }
        }
        .overlay(alignment: .bottom) { marker }
    }

    private func column(_ day: Day) -> some View {
        let level = share(day)
        return Button {
            withAnimation(Motion.unlessReduced(Motion.roll, reduceMotion)) { selected = day }
        } label: {
            VStack(spacing: 5) {
                Text(Weekdays.letter(day.weekday))
                    .font(Theme.Typeface.captionStrong)
                    .foregroundStyle(day == today ? Theme.accent : Theme.secondary)
                LevelDot(level: level, ink: Theme.ink, size: Theme.Size.day - 4, isFuture: day > today)
                    .animation(Motion.unlessReduced(Motion.step, reduceMotion), value: level)
                Text(day.start, format: .dateTime.day())
                    .font(Theme.Typeface.captionStrong)
                    .monospacedDigit()
                    .foregroundStyle(day > today ? Theme.secondary : Theme.ink)
                    .opacity(day == selected ? 0 : 1)
            }
            .frame(maxWidth: .infinity, minHeight: 84, alignment: .top)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .disabled(day > today)
        .accessibilityLabel(Text(day.start, format: .dateTime.weekday(.wide).month().day()))
        .accessibilityValue(day > today ? "" : LevelWords.describe(level))
        .accessibilityAddTraits(day == selected ? .isSelected : [])
    }

    /// Dot under the open day. In the other weeks it waits out of sight.
    @ViewBuilder
    private var marker: some View {
        let index = selected - start
        if (0..<7).contains(index) {
            GeometryReader { proxy in
                DotBall(mood: .smile)
                    .frame(width: 24, height: 24)
                    .rotationEffect(.degrees(360 * Double(index)))
                    .position(x: proxy.size.width / 7 * (CGFloat(index) + 0.5), y: 12)
            }
            .frame(height: 24)
            .allowsHitTesting(false)
            .transition(.opacity)
        }
    }
}
