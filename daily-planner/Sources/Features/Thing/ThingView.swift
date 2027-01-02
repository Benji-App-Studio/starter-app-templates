import SwiftData
import SwiftUI

/// One thing, close up: the cloth fills the page and hangs on its rope.
struct ThingView: View {
    let task: PlannerTask
    /// The day it was opened from; nil in the basket.
    let day: Date?

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var tasks: [PlannerTask]
    @State private var asksDelete = false
    @State private var wind = 0

    var body: some View {
        // After a delete the page is still on screen for a moment.
        if task.isDeleted || task.modelContext == nil {
            Theme.background.ignoresSafeArea()
        } else {
            page
        }
    }

    private var page: some View {
        let done = task.isDone(on: day)
        return VStack(spacing: 0) {
            rope
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    head
                    if !task.subtasks.isEmpty { steps }
                    if !task.notes.isEmpty {
                        Text(task.notes)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.ink)
                            .textSelection(.enabled)
                            .card()
                    }
                    if !task.isInBasket { facts }
                    actions
                }
                .padding(.horizontal, Theme.Spacing.gutter + Theme.Spacing.md)
                .padding(.top, Theme.Spacing.md)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .scrollBounceBehavior(.basedOnSize)
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(title: done ? "Not done after all" : "Done, fold it", fill: task.color.color) { finish() }
                    .padding(.horizontal, Theme.Spacing.gutter + Theme.Spacing.md)
                    .padding(.top, Theme.Spacing.sm)
                    .padding(.bottom, 34)
            }
        }
        .background(alignment: .top) {
            Color.clear.keyframeAnimator(initialValue: CGFloat.zero, trigger: wind) { [color = task.color] _, wind in
                Cloth(color: color, shape: ClothShape(left: 1, middle: 8, wind: wind))
            } keyframes: { _ in
                let strength: CGFloat = reduceMotion ? 0 : 1
                LinearKeyframe(0, duration: 0.3)
                CubicKeyframe(0.8 * strength, duration: 0.5)
                CubicKeyframe(-0.4 * strength, duration: 0.6)
                CubicKeyframe(0, duration: 0.7)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, 18)
        }
        .background(Sky.color(at: day == nil ? 600 : task.startMinute).ignoresSafeArea())
        .dynamicTypeSize(...Theme.pageTypeLimit)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit") { model.editor = .edit(task, day: day ?? model.today) }
                    .tint(Theme.ink)
            }
        }
        .toolbarVisibility(.hidden, for: .tabBar)
        .onAppear { wind += 1 }
    }

    private var rope: some View {
        Canvas { context, size in
            let curve = RopeCurve(from: 9, to: size.width - 9, y: 18, sag: 8)
            context.rope(curve.path())
            context.pulley(at: CGPoint(x: 9, y: 18))
            context.pulley(at: CGPoint(x: size.width - 9, y: 18))
            for part in [0.16, 0.84] {
                context.peg(at: CGPoint(x: size.width * part, y: curve.height(at: size.width * part)))
            }
        }
        .frame(height: 44)
        .padding(.horizontal, Theme.Spacing.sm)
        .accessibilityHidden(true)
    }

    private var head: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Image(systemName: task.symbol)
                .font(.title2.weight(.bold))
                .foregroundStyle(task.color.sign)
                .accessibilityHidden(true)
            Text(task.title)
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(when)
                .font(Theme.Typeface.title3.monospacedDigit())
                .foregroundStyle(Theme.ink)
        }
    }

    private var steps: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(task.checklist(on: day)) { step in
                SubtaskCheckRow(subtask: step, color: task.color.color) {
                    withAnimation(Motion.quick) { task.toggleStep(step.id, on: day) }
                    TaskActions.save(context)
                }
            }
        }
        .card(padding: Theme.Spacing.xs)
    }

    private var facts: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Label(task.repeatRule == .once ? "Does not repeat" : task.repeatRule.sentence, systemImage: "repeat")
            Label(alerts, systemImage: task.alerts.isEmpty ? "bell.slash" : "bell")
        }
        .font(Theme.Typeface.callout)
        .foregroundStyle(Theme.ink)
        .card()
    }

    private var actions: some View {
        FlowLayout {
            if task.isInBasket {
                action("Hang it today", "arrow.up.to.line") { hang() }
            } else if let day {
                action("To the basket", "basket") {
                    leave { model.say("In the basket", undo: TaskActions.toBasket(task, from: day, context: context)) }
                }
            }
            action("Copy", "plus.square.on.square") { model.editor = .copy(task, day: day ?? model.today) }
            action("Delete", "trash") { asksDelete = true }
                .confirmationDialog("Take \(task.title) away?", isPresented: $asksDelete, titleVisibility: .visible) {
                    if task.repeatRule == .once || day == nil {
                        Button("Delete", role: .destructive) { delete(.everyDay) }
                    } else {
                        Button("Only this day", role: .destructive) { delete(.onlyThisDay) }
                        Button("This day and all after it", role: .destructive) { delete(.fromThisDay) }
                        Button("Every day", role: .destructive) { delete(.everyDay) }
                    }
                }
        }
    }

    private func action(_ title: String, _ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(Theme.Typeface.subheadline.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.target)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        }
        .buttonStyle(PressStyle(scale: 0.96))
    }

    // MARK: Actions

    /// Goes back first and changes after it, so that the cloth is seen moving on the line.
    private func leave(then change: @escaping () -> Void) {
        // A second tap while the page closes does nothing.
        guard model.opened != nil else { return }
        model.opened = nil
        Task {
            try? await Task.sleep(for: .milliseconds(reduceMotion ? 250 : 480))
            withAnimation(Motion.step) { change() }
        }
    }

    private func finish() {
        leave { TaskActions.toggleDone(task, on: day, today: model.today, context: context) }
    }

    private func delete(_ scope: RepeatScope) {
        leave { model.say("Deleted", undo: TaskActions.delete(task, scope: scope, on: day, context: context)) }
    }

    private func hang() {
        let place = FreeTime.next(for: task, tasks: tasks, model: model)
        leave {
            let undo = TaskActions.hang(task, on: place.day, at: place.minute, context: context)
            model.show(task, on: place.day)
            model.say("\(TimeText.day(place.day, today: model.today)) at \(TimeText.clock(place.minute))", undo: undo)
        }
    }

    // MARK: Words

    private var when: String {
        guard let day, !task.isInBasket else {
            return task.duration > 0 ? "No time yet · \(DurationText.long(task.duration))" : "No time yet"
        }
        let time = task.duration > 0 ? TimeText.span(task.startMinute, task.endMinute) : TimeText.clock(task.startMinute)
        return "\(TimeText.day(day, today: model.today)), \(time)"
    }

    private var alerts: String {
        task.alerts.isEmpty ? "No alert" : task.alerts.sorted().map(\.title).joined(separator: ", ")
    }
}
