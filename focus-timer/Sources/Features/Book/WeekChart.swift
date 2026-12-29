import SwiftUI

/// Seven loaves rising: focused minutes per day. Arrows turn to other weeks; tapping a day shows
/// only that day under the chart, tapping it again shows the week.
struct WeekChart: View {
    let days: [BakeryLog.Day]
    @Binding var picked: Date?
    let canGoBack: Bool
    let canGoForward: Bool
    let onTurn: (Int) -> Void

    var body: some View {
        SettingsSection(title: heading) {
            VStack(spacing: Theme.Spacing.xs) {
                HStack {
                    turn("chevron.left", label: "Earlier week", enabled: canGoBack) { onTurn(-1) }
                    Spacer()
                    Text("\(BakeryLog.length(total)) FOCUSED")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.inkSoft)
                        .contentTransition(.numericText(value: Double(total)))
                    Spacer()
                    turn("chevron.right", label: "Later week", enabled: canGoForward) { onTurn(1) }
                }
                HStack(alignment: .bottom, spacing: Theme.Spacing.xs) {
                    ForEach(Array(days.enumerated()), id: \.offset) { _, day in bar(day) }
                }
                .padding(.bottom, Theme.Spacing.xs)
            }
        }
    }

    private var total: Int { shown.reduce(0) { $0 + $1.minutes } }
    private var shown: [BakeryLog.Day] { picked.map { date in days.filter { $0.date == date } } ?? days }
    private var most: Int { max(days.map(\.minutes).max() ?? 0, 1) }

    private var heading: String {
        if let picked { return picked.formatted(.dateTime.weekday(.wide).day().month(.abbreviated)).uppercased() }
        if !canGoForward { return "THIS WEEK" }
        guard let first = days.first?.date, let last = days.last?.date else { return "" }
        return (first..<last).formatted(.interval.day().month(.abbreviated)).uppercased()
    }

    private func bar(_ day: BakeryLog.Day) -> some View {
        let isPicked = picked == day.date
        let isToday = Calendar.current.isDateInToday(day.date)
        let height = day.minutes == 0 ? Theme.Stroke.ink * 2 : max(Theme.Size.chart * CGFloat(day.minutes) / CGFloat(most), Theme.Spacing.md)
        let shape = UnevenRoundedRectangle(topLeadingRadius: Theme.Radius.field, topTrailingRadius: Theme.Radius.field, style: .continuous)
        return Button { picked = isPicked ? nil : day.date } label: {
            VStack(spacing: Theme.Spacing.xxs) {
                Spacer(minLength: 0)
                if day.minutes > 0 {
                    Text(BakeryLog.length(day.minutes))
                        .font(Theme.Typeface.aside)
                        .foregroundStyle(Theme.inkSoft)
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Typeface.fit)
                }
                shape
                    .fill(day.minutes == 0 ? Theme.creamDeep : isPicked ? Theme.coral : Theme.honey)
                    .overlay(shape.strokeBorder(Theme.ink, lineWidth: day.minutes == 0 ? 0 : Theme.Stroke.thin))
                    .frame(height: height)
                Text(day.date.formatted(.dateTime.weekday(.narrow)))
                    .font(Theme.Typeface.label)
                    .foregroundStyle(isToday ? Theme.coral : Theme.ink)
            }
            .frame(maxWidth: .infinity)
            // Taller only when large text needs it, so every bar stands on the same line.
            .frame(minHeight: Theme.Size.chart + Theme.Size.hit)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
        .disabled(day.minutes == 0)
        .accessibilityLabel(day.date.formatted(.dateTime.weekday(.wide)))
        .accessibilityValue("\(day.minutes) minutes")
    }

    private func turn(_ symbol: String, label: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 17, weight: .black))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.2)
        .accessibilityLabel(label)
    }
}
