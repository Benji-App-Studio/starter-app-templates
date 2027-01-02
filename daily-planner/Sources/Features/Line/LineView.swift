import SwiftData
import SwiftUI

/// The first tab: one day on the line.
struct LineView: View {
    let onSettings: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var tasks: [PlannerTask]
    @Namespace private var namespace
    /// The day on the page. It follows `selectedDay` with the pull of the rope.
    @State private var shown: Date?
    /// 1 when the next day comes in from the right.
    @State private var direction = 1
    @State private var travel: CGFloat = 0
    @State private var wind = 0
    @State private var sheet: LineSheet?
    @State private var clear = false
    @State private var position = ScrollPosition(edge: .top)
    /// While the line is pulled sideways. It goes back by itself, also when the movement is cancelled.
    @GestureState private var isPulled = false

    var body: some View {
        let day = shown ?? model.selectedDay
        let ends = LinePlan.ends(tasks, on: day, wake: model.wakeMinute, bed: model.bedMinute)
        let plan = LinePlan(tasks: tasks, day: day, wake: ends.wake, bed: ends.bed)
        @Bindable var model = model
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    top(plan, day: day)
                    ZStack(alignment: .top) {
                        line(plan, day: day).id(day).transition(pull)
                    }
                }
            }
            .scrollPosition($position)
            .scrollIndicators(.hidden)
            .background {
                VStack(spacing: 0) { Sky.color(at: ends.wake); Sky.color(at: ends.bed) }.ignoresSafeArea()
            }
            .safeAreaInset(edge: .top, spacing: 0) { bar(day: day, sky: Sky.color(at: ends.wake)).switchesAtOnce() }
            .overlay { if clear { ClearLine(count: plan.done) { withAnimation(Motion.step) { clear = false } }.transition(reduceMotion ? .opacity : .move(edge: .top)) } }
            .toolbarVisibility(.hidden, for: .navigationBar)
            .thingPage(tab: .line, namespace: namespace)
        }
        .sheet(item: $sheet) { which in
            switch which {
            case .month: MonthSheet(tasks: tasks) { model.selectedDay = $0 }
            case .late:
                LateSheet(tasks: waiting(day), bed: ends.bed) { minutes in moveRest(by: minutes, day: day) }
            case .post(let anchor): PostSheet(anchor: anchor)
            }
        }
        .onChange(of: model.selectedDay) { old, new in pullTo(new, from: old) }
        // Something hangs again: the birds have to wait.
        .onChange(of: plan.open) { _, open in if open > 0 { withAnimation(Motion.step) { clear = false } } }
        .onAppear {
            // From here on a new day is pulled in; without a first day it would just be there.
            if shown == nil { shown = model.selectedDay }
            wind += 1
            showNow(plan, day: day)
        }
        .onChange(of: model.arriving) { _, id in
            if let id { withAnimation(Motion.step) { position.scrollTo(id: id.uuidString, anchor: .center) } }
        }
        .sensoryFeedback(.selection, trigger: model.selectedDay)
    }

    // MARK: Top

    private func bar(day: Date, sky: Color) -> some View {
        HStack(spacing: Theme.Spacing.xs) {
            Button { sheet = .month } label: {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(TimeText.day(day, today: model.today)).font(Theme.Typeface.title2)
                        Image(systemName: "chevron.down").font(.footnote.weight(.bold)).accessibilityHidden(true)
                    }
                    if abs(PlanDay.distance(from: model.today, to: day)) <= 1 {
                        Text(day.formatted(.dateTime.weekday(.wide).month(.wide).day())).font(Theme.Typeface.subheadline)
                    }
                }
                .foregroundStyle(Theme.ink)
                .frame(minHeight: Theme.Size.target)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityHint("Opens the month")
            Spacer(minLength: 0)
            if day != model.today {
                Button("Today") { model.selectedDay = model.today }
                    .font(Theme.Typeface.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.target)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                    .buttonStyle(PressStyle())
            }
            Button(action: onSettings) {
                Image(systemName: "gearshape.fill")
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.target, height: Theme.Size.target)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Settings")
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.xs)
        .background(sky.ignoresSafeArea())
        .overlay(alignment: .bottom) {
            // The line goes under the bar softly.
            LinearGradient(colors: [sky, sky.opacity(0)], startPoint: .top, endPoint: .bottom)
                .frame(height: 16)
                .offset(y: 16)
                .allowsHitTesting(false)
        }
    }

    private func top(_ plan: LinePlan, day: Date) -> some View {
        VStack(spacing: Theme.Spacing.sm) {
            let week = PlanDay.week(containing: day, firstWeekday: model.firstWeekday)
            ZStack {
                WeekLine(days: week, selected: day, today: model.today, tasks: tasks) { model.selectedDay = $0 } onWeek: { step in
                    model.selectedDay = PlanDay.adding(step * 7, to: day)
                }
                .id(week[0])
                .transition(pull)
            }
            if day == model.today, !leftovers.isEmpty, model.leftoversSeen != PlanDay.key(model.today) {
                LeftoversCard(tasks: leftovers, today: model.today, onToday: hangToday, onBasket: { task in
                    model.say("In the basket", undo: TaskActions.toBasket(task, from: task.day ?? model.today, context: context))
                }, onLetGo: { task in
                    let title = task.title
                    withAnimation(Motion.step) { model.say("Let go of \(title)", undo: TaskActions.delete(task, context: context)) }
                }, onLater: { withAnimation(Motion.step) { model.leftoversSeen = PlanDay.key(model.today) } })
            }
            summary(plan, day: day).switchesAtOnce()
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xs)
        .background(Sky.color(at: plan.items.first?.start ?? 420))
    }

    private func summary(_ plan: LinePlan, day: Date) -> some View {
        let isFull = plan.planned > model.dayLimit
        return HStack(spacing: Theme.Spacing.xs) {
            VStack(alignment: .leading, spacing: 2) {
                Text(plan.planned == 0 ? "Nothing hangs yet" : "\(DurationText.long(plan.planned)) planned")
                    .font(Theme.Typeface.subheadline.weight(.semibold))
                if isFull {
                    Text("More than a good day (\(DurationText.long(model.dayLimit)))")
                        .font(Theme.Typeface.caption)
                } else {
                    Text(day == model.today ? "\(DurationText.long(plan.free(after: model.nowMinute))) still free" : "\(DurationText.long(plan.free)) free")
                        .font(Theme.Typeface.caption)
                }
            }
            .foregroundStyle(Theme.ink)
            .accessibilityElement(children: .combine)
            Spacer(minLength: 0)
            if day == model.today, !waiting(day).isEmpty {
                Button { sheet = .late } label: {
                    Label("Running late", systemImage: "clock.arrow.trianglehead.counterclockwise.rotate.90")
                        .font(Theme.Typeface.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .frame(minHeight: Theme.Size.target)
                        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                }
                .buttonStyle(PressStyle())
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    // MARK: The line

    private func line(_ plan: LinePlan, day: Date) -> some View {
        let load = min(max(CGFloat(plan.planned) / CGFloat(max(model.dayLimit, 60)), 0.7), 1.7)
        return LineDay(plan: plan, day: day, now: day == model.today ? model.nowMinute : nil, isPast: day < model.today,
                       load: load, wind: wind, travel: travel, arriving: model.arriving, namespace: namespace,
                       onLanded: { model.arriving = nil },
                       onOpen: { model.opened = ThingRoute(task: $0, day: day, tab: .line) },
                       onToggle: { toggle($0, plan: plan, day: day) },
                       onAdd: { model.editor = .new(day: day, start: $0) },
                       onPost: { sheet = .post($0) })
            .animation(reduceMotion ? Motion.still : Motion.step, value: plan.items.map(\.id))
            // The finger may have come down on a cloth or on free rope. A pull is not a tap on it.
            .disabled(isPulled)
            .contentShape(.rect)
            .simultaneousGesture(DragGesture(minimumDistance: 30).updating($isPulled) { drag, isPulled, _ in
                if abs(drag.translation.width) > abs(drag.translation.height) { isPulled = true }
            }.onEnded { drag in
                // Pull the line sideways. An up or down movement belongs to the scroll view.
                guard abs(drag.translation.width) > 70, abs(drag.translation.width) > abs(drag.translation.height) * 2 else { return }
                model.selectedDay = PlanDay.adding(drag.translation.width < 0 ? 1 : -1, to: day)
            })
            .accessibilityAction(named: "Next day") { model.selectedDay = PlanDay.adding(1, to: day) }
            .accessibilityAction(named: "Last day") { model.selectedDay = PlanDay.adding(-1, to: day) }
    }

    private var pull: AnyTransition {
        reduceMotion ? .opacity
            : .asymmetric(insertion: .move(edge: direction > 0 ? .trailing : .leading),
                          removal: .move(edge: direction > 0 ? .leading : .trailing))
    }

    private func pullTo(_ day: Date, from old: Date) {
        direction = day > old ? 1 : -1
        clear = false
        withAnimation(reduceMotion ? Motion.still : Motion.pull) {
            shown = day
            if !reduceMotion { travel += CGFloat(direction) * 380 }
            position.scrollTo(edge: .top)
        }
        wind += 1
    }

    /// Opens today where the day is, not at breakfast when it is evening.
    private func showNow(_ plan: LinePlan, day: Date) {
        guard day == model.today, model.arriving == nil,
              let index = plan.standing(at: model.nowMinute) ?? (model.nowMinute >= plan.items.last?.start ?? 0 ? plan.items.count - 1 : nil),
              index > 2 else { return }
        position.scrollTo(id: plan.items[index].id, anchor: .center)
    }

    // MARK: Actions

    private func toggle(_ task: PlannerTask, plan: LinePlan, day: Date) {
        let finishes = !task.isDone(on: day)
        TaskActions.toggleDone(task, on: day, today: model.today, context: context)
        guard finishes, plan.open == 1, day == model.today else { return }
        Task {
            // First the last cloth folds, then the birds come.
            try? await Task.sleep(for: .seconds(1))
            if task.isDone(on: day) { withAnimation(reduceMotion ? Motion.still : Motion.step) { clear = true } }
        }
    }

    /// What has not started yet and is not done.
    private func waiting(_ day: Date) -> [PlannerTask] {
        LinePlan.things(tasks, on: day).filter { $0.startMinute >= model.nowMinute && !$0.isDone(on: day) }
    }

    private func moveRest(by minutes: Int, day: Date) {
        let undo = TaskActions.shift(waiting(day), by: minutes, on: day, context: context)
        model.say("Moved by \(DurationText.long(minutes))", undo: undo)
        if !reduceMotion { withAnimation(Motion.pull) { travel += CGFloat(minutes) * 6 } }
        wind += 1
    }

    /// Single things of the last seven days that were not done.
    private var leftovers: [PlannerTask] {
        tasks.filter { task in
            guard let day = task.day, task.anchor == nil, task.repeatRule == .once, !task.isDone(on: day) else { return false }
            return (1...7).contains(PlanDay.distance(from: day, to: model.today))
        }
        .sorted { ($0.day ?? .now, $0.startMinute) < ($1.day ?? .now, $1.startMinute) }
    }

    private func hangToday(_ task: PlannerTask) {
        let place = FreeTime.next(for: task, tasks: tasks, model: model, onlyToday: true)
        let undo = TaskActions.hang(task, on: model.today, at: place.minute, context: context)
        model.arriving = task.id
        model.say("Today at \(TimeText.clock(place.minute))", undo: undo)
    }
}

private enum LineSheet: Identifiable {
    case month, late, post(TaskAnchor)

    var id: String {
        switch self {
        case .month: "month"
        case .late: "late"
        case .post(let anchor): "post-\(anchor.rawValue)"
        }
    }
}
