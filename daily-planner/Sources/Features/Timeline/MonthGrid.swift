import SwiftUI

/// The month under the header, opened by tapping the month title. Picking a day closes it.
struct MonthGrid: View {
    @Binding var selection: Date
    let firstWeekday: Int
    let tasks: [PlannerTask]
    let onPick: () -> Void

    @State private var month: Date = PlanDay.today
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var forward = true

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            HStack {
                Button { step(-1) } label: {
                    Image(systemName: "chevron.left").frame(width: Theme.Size.target, height: Theme.Size.target)
                        .contentShape(.rect)
                }
                .accessibilityLabel("Previous month")
                Spacer()
                Text(month.formatted(.dateTime.month(.wide).year()))
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Button { step(1) } label: {
                    Image(systemName: "chevron.right").frame(width: Theme.Size.target, height: Theme.Size.target)
                        .contentShape(.rect)
                }
                .accessibilityLabel("Next month")
            }
            .buttonStyle(PressStyle())
            LazyVGrid(columns: columns, spacing: Theme.Spacing.xxs) {
                ForEach(PlanDay.weekdaySymbols(firstWeekday: firstWeekday), id: \.self) { symbol in
                    Text(symbol)
                        .font(Theme.Typeface.micro)
                        .foregroundStyle(Theme.muted)
                }
                ForEach(Array(PlanDay.monthGrid(for: month, firstWeekday: firstWeekday).enumerated()), id: \.offset) { _, day in
                    if let day {
                        DayCell(date: day, isSelected: day == PlanDay.start(selection),
                                dots: Array(DayPlan.dots(tasks, on: day).prefix(3)),
                                count: DayPlan.tasks(tasks, on: day).count, showsWeekday: false) {
                            selection = day
                            onPick()
                        }
                    } else {
                        Color.clear.frame(height: Theme.Size.target)
                    }
                }
            }
            .id(month)
            .transition(Motion.slide(forward: forward, reduceMotion: reduceMotion))
            .sensoryFeedback(.selection, trigger: month)
        }
        .card(padding: Theme.Spacing.sm)
        .onAppear { month = selection }
    }

    private func step(_ months: Int) {
        forward = months > 0
        withAnimation(Motion.step) {
            month = PlanDay.calendar.date(byAdding: .month, value: months, to: month) ?? month
        }
    }
}
