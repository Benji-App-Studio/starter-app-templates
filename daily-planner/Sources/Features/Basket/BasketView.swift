import SwiftData
import SwiftUI

/// What has no time yet. "Hang it" finds the next free place on the line.
struct BasketView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \PlannerTask.createdAt, order: .reverse) private var tasks: [PlannerTask]
    @Namespace private var namespace

    var body: some View {
        let all = tasks.filter { $0.isInBasket && $0.anchor == nil }
        let open = all.filter { !$0.isDone(on: nil) }
        let done = all.filter { $0.isDone(on: nil) }
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.md) {
                    PageHeader(title: "Basket", text: open.isEmpty ? "Put in what has no time yet." : "No time yet. Hang it when there is room.")
                    WickerBasket(colors: open.map(\.color))
                        .frame(maxWidth: 260)
                        .frame(height: 170)
                        .animation(Motion.step, value: open.count)
                    ForEach(open) { task in
                        BasketRow(task: task, onOpen: { openPage(task) }, onHang: { hang(task) }, onToggle: { toggle(task) })
                            .matchedTransitionSource(id: task.id, in: namespace)
                            // Up and out of the basket, towards the line.
                            .transition(reduceMotion ? .opacity : .asymmetric(
                                insertion: .move(edge: .top).combined(with: .opacity),
                                removal: .offset(y: -500).combined(with: .scale(scale: 0.7)).combined(with: .opacity)))
                    }
                    if !done.isEmpty { doneCard(done) }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.md)
                .padding(.bottom, Theme.Spacing.section)
                .animation(reduceMotion ? Motion.still : Motion.step, value: open.map(\.id))
            }
            .background(Theme.background)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .thingPage(tab: .basket, namespace: namespace)
        }
    }

    private func doneCard(_ done: [PlannerTask]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Done without a time")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .padding(.bottom, Theme.Spacing.xxs)
            ForEach(done) { task in
                Button { toggle(task) } label: {
                    HStack(spacing: Theme.Spacing.sm) {
                        Image(systemName: "checkmark.circle.fill").font(.title3).foregroundStyle(task.color.color)
                        Text(task.title).foregroundStyle(Theme.secondary).multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                    }
                    .frame(minHeight: Theme.Size.target)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Not done: \(task.title)")
            }
            Button("Empty this list") {
                var undo = Undo()
                for task in done {
                    undo.before.append(TaskSnapshot(task))
                    context.delete(task)
                }
                TaskActions.save(context)
                model.say("Emptied", undo: undo)
            }
            .font(Theme.Typeface.subheadline.weight(.semibold))
            .foregroundStyle(Theme.ink)
            .frame(minHeight: Theme.Size.target)
        }
        .font(Theme.Typeface.body)
        .card()
    }

    private func openPage(_ task: PlannerTask) { model.opened = ThingRoute(task: task, day: nil, tab: .basket) }

    private func toggle(_ task: PlannerTask) {
        TaskActions.toggleDone(task, on: nil, today: model.today, context: context)
    }

    private func hang(_ task: PlannerTask) {
        let place = FreeTime.next(for: task, tasks: tasks, model: model)
        let undo = TaskActions.hang(task, on: place.day, at: place.minute, context: context)
        model.say("\(TimeText.day(place.day, today: model.today)) at \(TimeText.clock(place.minute))", undo: undo)
        Task {
            // It flies out of the basket, then drops onto the line.
            try? await Task.sleep(for: .milliseconds(reduceMotion ? 200 : 420))
            model.show(task, on: place.day)
        }
    }
}
