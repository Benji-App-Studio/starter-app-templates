import SwiftUI

/// The last seven days as bars, with a check under each day that reached the goal.
struct WeekStrip: View {
    let index: ActivityIndex
    let goal: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var grown = false

    private var days: [Date] {
        let today = DateMath.startOfDay(.now)
        return (0..<7).reversed().map { DateMath.addDays(-$0, to: today) }
    }

    private var peak: Int { max(goal, days.map { index.steps(on: $0) }.max() ?? 0) }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack {
                Text("Last 7 days")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Text("\(days.filter { index.steps(on: $0) >= goal }.count) of 7 goals")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            HStack(alignment: .bottom, spacing: Theme.Spacing.xs) {
                ForEach(days, id: \.self) { day in
                    let steps = index.steps(on: day)
                    let hit = steps >= goal
                    VStack(spacing: Theme.Spacing.xs) {
                        RoundedRectangle(cornerRadius: Theme.Radius.bar)
                            .fill(hit ? Theme.accent : Theme.accent.opacity(0.3))
                            .frame(height: grown
                                   ? max(Theme.Size.barFloor, Theme.Size.weekStrip * Double(steps) / Double(max(1, peak)))
                                   : Theme.Size.barFloor)
                            .frame(height: Theme.Size.weekStrip, alignment: .bottom)
                        Image(systemName: hit ? "checkmark.circle.fill" : "circle")
                            .font(.caption)
                            .foregroundStyle(hit ? Theme.mint : Theme.muted)
                        Text(day.formatted(.dateTime.weekday(.narrow)))
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Calendar.current.isDateInToday(day) ? Theme.ink : Theme.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(day.formatted(.dateTime.weekday(.wide))), \(steps.formatted()) steps\(hit ? ", goal reached" : "")")
                }
            }
            .dynamicTypeSize(...Theme.TypeCap.chart)
        }
        .card()
        .onAppear {
            withAnimation(Motion.gated(Motion.chart, reduceMotion: reduceMotion)) { grown = true }
            if reduceMotion { grown = true }
        }
    }
}
