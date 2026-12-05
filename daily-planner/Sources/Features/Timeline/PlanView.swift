import SwiftData
import SwiftUI

/// The Timeline tab: month header, week strip, and the selected day as a line of tasks with the
/// free time between them and "now" marked on today.
struct PlanView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(filter: #Predicate<PlannerTask> { $0.day != nil }) private var tasks: [PlannerTask]

    @State private var monthOpen = false
    @State private var detail: PlannerTask?
    @State private var lastDay = PlanDay.today
    @State private var forward = true

    var body: some View {
        @Bindable var model = model
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                PlanHeader(day: model.selectedDay, monthOpen: monthOpen) {
                    withAnimation(Motion.step) { monthOpen.toggle() }
                } onToday: {
                    withAnimation(Motion.step) { model.selectedDay = PlanDay.today }
                }
                if monthOpen {
                    MonthGrid(selection: $model.selectedDay, firstWeekday: model.firstWeekday, tasks: tasks) {
                        withAnimation(Motion.step) { monthOpen = false }
                    }
                    .transition(reduceMotion ? .opacity : .opacity.combined(with: .move(edge: .top)))
                } else {
                    WeekStrip(selection: $model.selectedDay, firstWeekday: model.firstWeekday, tasks: tasks)
                }
                Divider().overlay(Theme.hairline)
                SwiftUI.TimelineView(.everyMinute) { timeline in
                    dayList(now: timeline.date)
                }
                .id(model.selectedDay)
                .transition(Motion.slide(forward: forward, reduceMotion: reduceMotion))
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, Theme.Size.fab + Theme.Size.fabLift)
        }
        .scrollIndicators(.hidden)
        .background(Theme.background)
        .sensoryFeedback(.selection, trigger: monthOpen)
        .onChange(of: model.selectedDay) { old, new in
            forward = new > old
        }
        .sheet(item: $detail) { task in
            TaskDetailSheet(task: task, day: model.selectedDay)
        }
    }

    @ViewBuilder
    private func dayList(now: Date) -> some View {
        let day = model.selectedDay
        let dayTasks = DayPlan.tasks(tasks, on: day)
        if dayTasks.isEmpty {
            EmptyDay(isPast: day < PlanDay.today) { model.newTask(day: day) }
        } else {
            let items = DayPlan.items(for: dayTasks, day: day, now: now)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    Group {
                        switch item {
                        case .task(let task):
                            TaskRow(task: task, day: day, showsConnector: index < items.count - 1) {
                                detail = task
                            } onToggle: {
                                TaskActions.toggleDone(task, on: day, context: context)
                            }
                        case .gap(let start, let end):
                            GapRow(start: start, end: end) { model.newTask(day: day, start: start) }
                        case .now(let minute, let next):
                            NowRow(minute: minute, nextStart: next) {
                                model.newTask(day: day, start: (minute / 15 + 1) * 15)
                            }
                        }
                    }
                    .transition(reduceMotion ? .opacity : .opacity.combined(with: .offset(y: 8)))
                }
            }
            .animation(Motion.step, value: items.map(\.id))
        }
    }
}
