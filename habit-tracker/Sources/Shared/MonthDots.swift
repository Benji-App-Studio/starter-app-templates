import SwiftUI

/// One month as dots, with its own arrows. Days can be opened when `select` is set.
struct MonthDots: View {
    /// 0 to 1 for a day, or nil when nothing was due.
    let level: (Day) -> Double?
    let ink: Color
    let today: Day
    /// Nothing is shown before this day's month.
    let first: Day
    var selected: Day?
    var select: ((Day) -> Void)?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var back = 0
    @State private var goesForward = false

    private var month: Day { today.month(after: -back) }

    private var canGoBack: Bool { month > first.startOfMonth }

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            HStack {
                Text(month.start, format: .dateTime.month(.wide).year())
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                Spacer(minLength: 0)
                arrow("chevron.left", label: "Month before", by: 1, isOn: canGoBack)
                arrow("chevron.right", label: "Month after", by: -1, isOn: back > 0)
            }
            // Months are pages next to each other: the one before comes from the left.
            ZStack(alignment: .top) {
                days
                    .id(month)
                    .transition(Motion.strip(forward: goesForward, reduceMotion: reduceMotion))
            }
            .clipped()
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private func arrow(_ symbol: String, label: String, by months: Int, isOn: Bool) -> some View {
        Button {
            goesForward = months < 0
            // One tick later, so the page that leaves knows its way too.
            Task { withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) { back += months } }
        } label: {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .bold))
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .foregroundStyle(Theme.ink)
        .opacity(isOn ? 1 : Theme.Opacity.disabled)
        .disabled(!isOn)
        .accessibilityLabel(label)
    }

    private var days: some View {
        let lead = month - month.startOfWeek
        let rows = (lead + month.daysInMonth + 6) / 7
        return Grid(horizontalSpacing: 0, verticalSpacing: 2) {
            GridRow {
                ForEach(Weekdays.weekOrder, id: \.self) { weekday in
                    Text(Weekdays.letter(weekday))
                        .font(Theme.Typeface.micro)
                        .foregroundStyle(Theme.secondary)
                        .frame(maxWidth: .infinity)
                        .accessibilityHidden(true)
                }
            }
            ForEach(0..<rows, id: \.self) { row in
                GridRow {
                    ForEach(0..<7, id: \.self) { column in
                        let index = row * 7 + column - lead
                        if (0..<month.daysInMonth).contains(index) {
                            cell(month + index)
                        } else {
                            Color.clear.frame(height: 1)
                        }
                    }
                }
            }
        }
    }

    private func cell(_ day: Day) -> some View {
        let level = level(day)
        return Button { select?(day) } label: {
            VStack(spacing: 2) {
                Text(day.start, format: .dateTime.day())
                    .font(Theme.Typeface.micro)
                    .monospacedDigit()
                    .foregroundStyle(day == selected ? Theme.paper : day == today ? Theme.accent : Theme.secondary)
                    .frame(minWidth: 22, minHeight: 16)
                    .background(day == selected ? Theme.ink : .clear, in: .capsule)
                LevelDot(level: level, ink: ink, size: 24, isFuture: day > today)
            }
            .frame(maxWidth: .infinity, minHeight: 46)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .disabled(select == nil || day > today || day < first)
        .accessibilityLabel(Text(day.start, format: .dateTime.month(.wide).day()))
        .accessibilityValue(day > today ? "" : LevelWords.describe(level))
        .accessibilityAddTraits(day == selected ? .isSelected : [])
    }
}
