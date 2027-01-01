import SwiftData
import SwiftUI

/// The open day: its name, the week as dots, and a sheet for every habit that is due.
struct TodayView: View {
    @Binding var path: [Route]
    let addHabit: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(filter: #Predicate<Habit> { !$0.isArchived }, sort: \Habit.sortOrder) private var habits: [Habit]
    @Namespace private var sheets
    @State private var day = Day.today
    @State private var filter: TimeOfDay?
    @State private var editing: Habit?
    @State private var hasLanded = false

    /// True until the sheet from the price page has landed here.
    private var isArriving: Bool { !hasLanded && !reduceMotion && model.places.firstRun != nil }

    private struct Item: Identifiable {
        let habit: Habit
        let record: HabitRecord
        var id: UUID { habit.id }
    }

    var body: some View {
        let items = habits.map { Item(habit: $0, record: $0.record(today: model.today)) }
        let shown = items.filter { !$0.habit.isHidden }
        let records = shown.map(\.record)
        let due = shown.filter { isOnPress($0) }
        let listed = due.filter { filter == nil || $0.habit.time == filter || $0.habit.time == .anytime }
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    header(StreakMath.summary(records, on: day)).inked()
                    if habits.isEmpty {
                        EmptyPress(add: addHabit).inked(1)
                    } else {
                        WeekRow(share: { StreakMath.summary(records, on: $0).share }, today: model.today, selected: $day).inked(1)
                        if !model.tipDone, !listed.isEmpty { hint.inked(2).transition(Motion.words(reduceMotion: reduceMotion)) }
                        if listed.isEmpty { restingNote }
                        TileGrid(columns: typeSize.isAccessibilitySize ? 1 : 2, spacing: Theme.Spacing.sm) {
                            ForEach(listed) { item in
                                tile(item, isFirst: item.id == listed.first?.id)
                            }
                        }
                        .animation(Motion.unlessReduced(Motion.step, reduceMotion), value: listed.map(\.id))
                        quiet(items)
                    }
                    if day == model.today { MoodStrip(today: model.today).inked(3) }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Size.barRoom)
                .animation(Motion.unlessReduced(Motion.step, reduceMotion), value: model.tipDone)
            }
            .scrollIndicators(.hidden)
            .scrollClipDisabled(isArriving)
            .background(Theme.background)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .routes(in: sheets)
        }
        .sheet(item: $editing) { habit in
            NavigationStack { HabitEditorView(habit: habit) }
        }
        .onChange(of: model.today) { old, new in
            if day == old || day > new { day = new }
        }
        .onAppear(perform: arrive)
        .sensoryFeedback(.selection, trigger: day)
    }

    /// Due that day, or skipped, or logged although it was not due.
    private func isOnPress(_ item: Item) -> Bool {
        item.record.isDue(day) || item.habit.isSkipped(on: day) || (item.record.share[day] ?? 0) > 0
    }

    private func header(_ summary: DaySummary) -> some View {
        ScreenHeader(title: title, message: message(summary)) {
            HStack(spacing: Theme.Spacing.xs) {
                if Set(habits.map(\.time)).subtracting([.anytime]).isEmpty == false { filterMenu }
                CircleIconButton(symbol: "plus", label: "New habit", filled: true, action: addHabit)
            }
        }
    }

    private var title: String {
        switch model.today - day {
        case 1: "Yesterday"
        default: day.start.formatted(.dateTime.weekday(.wide))
        }
    }

    private func message(_ summary: DaySummary) -> String {
        let date = day.start.formatted(.dateTime.month(.wide).day())
        if summary.due == 0 { return date }
        if summary.done == summary.due { return "\(date), all done" }
        return "\(date), \(summary.done) of \(summary.due) done"
    }

    private var filterMenu: some View {
        Menu {
            Picker("Time of day", selection: $filter) {
                Text("All day").tag(TimeOfDay?.none)
                ForEach([TimeOfDay.morning, .afternoon, .evening]) { Text($0.title).tag(Optional($0)) }
            }
        } label: {
            Image(systemName: "line.3.horizontal.decrease")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(filter == nil ? Theme.ink : Theme.paper)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .background(filter == nil ? Theme.paper : Theme.ink, in: .circle)
        }
        .accessibilityLabel("Time of day")
        .accessibilityValue(filter?.title ?? "All day")
    }

    private var hint: some View {
        HStack(spacing: Theme.Spacing.sm) {
            DotView(size: 52)
            Text("Done for today? Tap the round button, and Dot prints one day of ink.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    private var restingNote: some View {
        HStack(spacing: Theme.Spacing.sm) {
            DotView(mood: .sleepy, size: 64)
            Text(filter.map { "Nothing for the \($0.title.lowercased())." } ?? "Nothing is due. The sheets wait for the next day.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .frame(minHeight: 96)
    }

    private func tile(_ item: Item, isFirst: Bool) -> some View {
        let route = Route.habit(item.habit)
        return HabitTile(habit: item.habit, record: item.record, day: day, isArriving: isArriving && isFirst) { path.append(route) }
            .matchedTransitionSource(id: route, in: sheets)
            .contextMenu { actions(item.habit) }
            .modifier(Arrival(origin: isFirst && !reduceMotion ? model.places.firstRun : nil))
            .zIndex(isFirst ? 1 : 0)
    }

    @ViewBuilder
    private func actions(_ habit: Habit) -> some View {
        Button(habit.isSkipped(on: day) ? "Do not skip" : "Skip this day", systemImage: "forward.end") {
            HabitActions.toggleSkip(habit, on: day, in: context)
        }
        Button("Edit", systemImage: "pencil") { editing = habit }
        Button("Hide", systemImage: "eye.slash") { HabitActions.setHidden(true, for: habit, in: context) }
    }

    @ViewBuilder
    private func quiet(_ items: [Item]) -> some View {
        let resting = items.filter { !$0.habit.isHidden && !isOnPress($0) && $0.record.created <= day }.map(\.habit)
        let hidden = items.map(\.habit).filter(\.isHidden)
        if !resting.isEmpty {
            QuietHabits(title: "Not due", habits: resting, detail: { Weekdays.describe($0.daySet) }) { path.append(.habit($0)) }
        }
        if !hidden.isEmpty {
            QuietHabits(title: "Hidden", habits: hidden, detail: { Weekdays.describe($0.daySet) }) { path.append(.habit($0)) }
        }
    }

    /// Straight from the first run, the first sheet comes along with the picture it will have. Once it
    /// is here the ink lifts off: the days are still to be done.
    private func arrive() {
        guard model.places.firstRun != nil else { return }
        Task {
            try? await Task.sleep(for: .milliseconds(900))
            model.places.firstRun = nil
            hasLanded = true
        }
    }
}
