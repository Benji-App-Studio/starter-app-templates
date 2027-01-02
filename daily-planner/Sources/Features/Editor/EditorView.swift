import SwiftData
import SwiftUI

/// New, change or copy. The cloth at the top is the thing itself: its name is written on it, and it
/// takes the color, the sign and the length while you choose them.
struct EditorView: View {
    let target: EditorTarget

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var tasks: [PlannerTask]
    @State private var draft: TaskDraft
    @State private var original: TaskDraft
    /// The draft after the last time its words were read. What differs from it was set by hand.
    @State private var asRead: TaskDraft
    @State private var keepsWords = false
    @State private var asksScope = false
    @State private var asksLeave = false
    @State private var picksSign = false
    @State private var wind = 0
    @FocusState private var writes: Bool

    init(target: EditorTarget, model: AppModel) {
        self.target = target
        let draft: TaskDraft
        switch target {
        case .new(let day, let start):
            draft = TaskDraft(day: day, start: start ?? Self.defaultStart(model, day), color: model.themeColor, alerts: model.defaultAlerts)
        case .newInBasket:
            var new = TaskDraft(day: model.today, start: Self.defaultStart(model, model.today), color: model.themeColor, alerts: model.defaultAlerts)
            new.inBasket = true
            draft = new
        case .edit(let task, let day):
            draft = TaskDraft(task: task, day: day)
        case .copy(let task, let day):
            draft = Self.copy(of: task, day: day, isPro: model.entitled)
        }
        _draft = State(initialValue: draft)
        _asRead = State(initialValue: draft)
        _original = State(initialValue: draft)
    }

    private static func defaultStart(_ model: AppModel, _ day: Date) -> Int {
        day == model.today ? min((model.nowMinute + 14) / 15 * 15, max(model.bedMinute - 15, 1425)) : max(model.wakeMinute, 9 * 60)
    }

    /// A copy is a new thing: its steps are open, and without Pro it has only what is free.
    private static func copy(of task: PlannerTask, day: Date, isPro: Bool) -> TaskDraft {
        var draft = TaskDraft(task: task, day: day)
        draft.tick(like: [])
        if !isPro {
            draft.repeatRule = .once
            draft.alerts = draft.alerts.filter(TaskAlert.defaults.contains)
        }
        return draft
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                EditorCloth(draft: $draft, wind: wind, picksSign: $picksSign, writes: $writes) { useWords() }
                if let words { readAs(words) }
                if picksSign { SignPicker(draft: $draft) { model.showPlans(.signs) } }
                WhenCard(draft: $draft, tasks: tasks, editing: editingID)
                if !draft.inBasket {
                    RepeatCard(draft: $draft, wasRepeat: original.repeatRule) { model.showPlans(.repeats) }
                    AlertsCard(draft: $draft, had: original.alerts) { model.showPlans(.alerts) }
                }
                StepsCard(steps: $draft.subtasks)
                TextField("A note", text: $draft.notes, axis: .vertical)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2...8)
                    .card()
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Theme.background)
        .safeAreaInset(edge: .top, spacing: 0) { bar }
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: saveTitle, fill: draft.color.color, action: save)
                .disabled(!draft.canSave)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.background)
        }
        .dynamicTypeSize(...Theme.pageTypeLimit)
        .interactiveDismissDisabled(draft != original)
        .confirmationDialog("Change which days?", isPresented: $asksScope, titleVisibility: .visible) {
            Button("Only this day") { store(.onlyThisDay) }
            Button("This day and all after it") { store(.fromThisDay) }
            Button("Every day") { store(.everyDay) }
        }
        .confirmationDialog("Leave without saving?", isPresented: $asksLeave, titleVisibility: .visible) {
            Button("Leave", role: .destructive) { dismiss() }
            Button("Stay", role: .cancel) {}
        }
        .sheet(item: Bindable(model).paywall) { reason in
            PaywallView(reason: reason, isSheet: true) { model.paywall = nil }
        }
        .onAppear { if isNew { writes = true } }
        .onChange(of: draft.title) { _, title in
            if !draft.symbolPicked { draft.symbol = TaskSymbols.guess(for: title) }
        }
        .onChange(of: draft.color) { wind += 1 }
        // From here on the cards below say what counts.
        .onChange(of: writes) { _, typing in if !typing { useWords() } }
    }

    private var bar: some View {
        HStack {
            SheetCloseButton { if draft == original { dismiss() } else { asksLeave = true } }
            Spacer()
            Text(barTitle)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            Color.clear.frame(width: Theme.Size.target, height: 1)
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .padding(.horizontal, Theme.Spacing.sm)
        .padding(.top, Theme.Spacing.sm)
        .background(Theme.background)
    }

    // MARK: Words that hold a time

    /// What "Gym tomorrow 6pm 45 min" means, while it is still in the name.
    private var words: QuickText? {
        guard isNew, !keepsWords, !draft.title.isEmpty else { return nil }
        let found = QuickText(draft.title, today: model.today)
        return found.isPlain ? nil : found
    }

    private func readAs(_ words: QuickText) -> some View {
        HStack(spacing: Theme.Spacing.xs) {
            Button(action: useWords) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(words.title).font(Theme.Typeface.subheadline.weight(.semibold))
                    Text(meaning(words)).font(Theme.Typeface.subheadline.monospacedDigit())
                }
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityHint("Uses this day and time")
            SheetCloseButton { keepsWords = true }.accessibilityLabel("Keep the words as they are")
        }
        .card(padding: Theme.Spacing.sm)
    }

    /// What will be saved. A day, a time or a length that was set by hand counts more than the words.
    private func meaning(_ words: QuickText) -> String {
        let read = reading(words)
        if read.inBasket { return "No time yet" }
        return [words.day.map { _ in TimeText.day(read.day, today: model.today) }, words.minute.map { _ in TimeText.clock(read.startMinute) },
                words.duration.map { _ in DurationText.long(read.duration) }]
            .compactMap(\.self).joined(separator: " · ")
    }

    private func reading(_ words: QuickText) -> TaskDraft {
        var read = draft
        read.title = words.title
        if let day = words.day, draft.day == asRead.day { read.day = day }
        if let minute = words.minute, draft.startMinute == asRead.startMinute {
            read.startMinute = PlanDay.lineMinute(minute, bed: model.bedMinute)
        }
        if let duration = words.duration, draft.duration == asRead.duration { read.duration = duration }
        if words.day != nil || words.minute != nil, draft.inBasket == asRead.inBasket { read.inBasket = false }
        return read
    }

    private func useWords() {
        guard let words else { return }
        withAnimation(reduceMotion ? Motion.still : Motion.step) {
            draft = reading(words)
        }
        asRead = draft
        wind += 1
    }

    // MARK: Saving

    private var isNew: Bool {
        switch target {
        case .new, .newInBasket: true
        default: false
        }
    }

    private var editingID: UUID? {
        if case .edit(let task, _) = target { task.id } else { nil }
    }

    private var barTitle: String {
        switch target {
        case .new, .newInBasket: "New"
        case .edit: "Change"
        case .copy: "Copy"
        }
    }

    private var saveTitle: String {
        if case .edit = target { return "Save" }
        return draft.inBasket ? "Into the basket" : "Hang it on the line"
    }

    private func save() {
        useWords()
        if case .edit(let task, _) = target, task.repeatRule != .once, draft != original {
            asksScope = true
        } else {
            store(.everyDay)
        }
    }

    private func store(_ scope: RepeatScope) {
        let saved: PlannerTask
        if case .edit(let task, let day) = target {
            saved = TaskActions.update(task, with: draft, scope: scope, on: day, context: context)
            if saved !== task { model.opened = nil }
        } else {
            saved = draft.makeTask()
            context.insert(saved)
            TaskActions.save(context)
        }
        let moved = original.day != draft.day || original.startMinute != draft.startMinute || original.inBasket != draft.inBasket
        dismiss()
        if saved.isInBasket {
            if original.inBasket, editingID != nil { return }
            model.opened = nil
            model.tab = .basket
            model.say("In the basket")
        } else if editingID == nil || moved {
            model.opened = nil
            model.show(saved, on: saved.repeatRule == .once ? saved.day ?? draft.day : draft.day)
        }
    }
}
