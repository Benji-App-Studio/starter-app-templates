import SwiftUI

/// Seven days; swipe sideways for the previous or next week.
struct WeekStrip: View {
    @Binding var selection: Date
    let firstWeekday: Int
    let tasks: [PlannerTask]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var forward = true

    var body: some View {
        let week = PlanDay.week(containing: selection, firstWeekday: firstWeekday)
        HStack(spacing: 0) {
            ForEach(week, id: \.self) { day in
                DayCell(date: day, isSelected: day == PlanDay.start(selection),
                        dots: DayPlan.dots(tasks, on: day), count: DayPlan.tasks(tasks, on: day).count) {
                    selection = day
                }
            }
        }
        .id(week.first)
        .transition(Motion.slide(forward: forward, reduceMotion: reduceMotion))
        .contentShape(.rect)
        .gesture(
            DragGesture(minimumDistance: 24)
                .onEnded { value in
                    guard abs(value.translation.width) > 50,
                          abs(value.translation.width) > abs(value.translation.height) else { return }
                    move(weeks: value.translation.width < 0 ? 1 : -1)
                }
        )
        .accessibilityAction(named: "Next week") { move(weeks: 1) }
        .accessibilityAction(named: "Previous week") { move(weeks: -1) }
        .sensoryFeedback(.selection, trigger: selection)
    }

    private func move(weeks: Int) {
        forward = weeks > 0
        withAnimation(Motion.step) {
            selection = PlanDay.adding(weeks * 7, to: selection)
        }
    }
}
