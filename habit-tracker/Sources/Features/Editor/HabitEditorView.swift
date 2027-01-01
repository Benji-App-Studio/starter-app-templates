import SwiftData
import SwiftUI

/// Making or changing a habit. The sheet at the top shows what every choice does to the print.
struct HabitEditorView: View {
    private let habit: Habit?
    private let onSave: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var draft: HabitDraft
    /// Decides the second ink of a habit that does not exist yet.
    @State private var sheetID = UUID()
    @State private var isPickingIcon = false
    @State private var reminderPrompt: ReminderPromptMode?
    @State private var locked: ProFeature?
    @State private var reminderTime: Date
    @FocusState private var focus: Field?

    private enum Field { case name, note, goal, unit }

    init(preset: HabitPreset?, onSave: @escaping () -> Void) {
        habit = nil
        self.onSave = onSave
        _draft = State(initialValue: preset.map(HabitDraft.init(preset:)) ?? HabitDraft())
        _reminderTime = State(initialValue: (preset?.time ?? .anytime).clock.date())
    }

    init(habit: Habit) {
        self.habit = habit
        onSave = {}
        _draft = State(initialValue: HabitDraft(habit: habit))
        _sheetID = State(initialValue: habit.id)
        _reminderTime = State(initialValue: (habit.reminder ?? habit.time.clock).date())
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                identity
                EditorInks(selection: $draft.color)
                goal
                EditorDays(draft: $draft, isNew: habit == nil)
                extras
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .background(Theme.background)
        .sensoryFeedback(.selection, trigger: draft.color)
        .sensoryFeedback(.selection, trigger: draft.icon)
        .sensoryFeedback(.selection, trigger: draft.kind)
        .navigationTitle(habit == nil ? "New habit" : "Edit habit")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if habit != nil {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            }
            if focus == .goal {
                ToolbarItem(placement: .keyboard) {
                    Button("Done") { focus = nil }.frame(maxWidth: .infinity, alignment: .trailing)
                }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryButton(title: "Save", isEnabled: draft.isValid, action: save)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.background)
        }
        .presentationBackground(Theme.background)
        .sheet(isPresented: $isPickingIcon) { IconPicker(selection: $draft.icon, ink: draft.color) }
        .sheet(item: $reminderPrompt) { ReminderPromptSheet(mode: $0) }
        .localPaywall($locked)
        .onChange(of: reminderTime) { _, time in
            if draft.reminder != nil { draft.reminder = ClockTime(date: time) }
        }
    }

    /// The number of the sheet that is on the press, so editing does not show another picture.
    private var sheetNumber: Int {
        habit.map { InkMath.finished(InkMath.total($0.record(today: model.today), through: model.today)) } ?? 0
    }

    private var identity: some View {
        VStack(spacing: Theme.Spacing.md) {
            Button { isPickingIcon = true } label: {
                PressView(sheet: draft.sheet(id: sheetID, number: sheetNumber), days: Double(PrintSheet.length))
                    .padding(Theme.Size.margin)
                    .sheetOfPaper()
                    .frame(width: 168, height: 168)
                    .overlay(alignment: .bottomTrailing) {
                        Image(systemName: "pencil")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(Theme.paper)
                            .frame(width: 34, height: 34)
                            .background(Theme.ink, in: .circle)
                            .offset(x: 8, y: 8)
                    }
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Change picture")
            VStack(spacing: 0) {
                TextField("Name", text: $draft.name)
                    .font(Theme.Typeface.heading)
                    .focused($focus, equals: .name)
                    .submitLabel(.done)
                    .frame(minHeight: 50)
                Theme.hairline.frame(height: 1)
                TextField("Why, or how (optional)", text: $draft.note, axis: .vertical)
                    .font(Theme.Typeface.body)
                    .lineLimit(1...4)
                    .focused($focus, equals: .note)
                    .padding(.vertical, Theme.Spacing.sm)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .background(Theme.paper, in: .rect(cornerRadius: Theme.Radius.card))
        }
        .frame(maxWidth: .infinity)
    }

    private var goal: some View {
        EditorSection(title: "How much", footer: goalHint) {
            VStack(spacing: 0) {
                HStack(spacing: Theme.Spacing.xs) {
                    ForEach(HabitKind.allCases) { kind in
                        Button { setKind(kind) } label: {
                            HStack(spacing: 5) {
                                Text(kind.title)
                                if kind == .quit, !model.entitled { Image(systemName: "lock.fill").font(.system(size: 11, weight: .bold)) }
                            }
                            .font(Theme.Typeface.label)
                            .foregroundStyle(draft.kind == kind ? Theme.paper : Theme.ink)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                            .background(draft.kind == kind ? Theme.ink : Theme.sunken, in: .capsule)
                            .contentShape(.capsule)
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityAddTraits(draft.kind == kind ? .isSelected : [])
                    }
                }
                .padding(.vertical, Theme.Spacing.sm)
                amount
                Theme.hairline.frame(height: 1)
                HStack {
                    Text("Counted in")
                    TextField("glasses, min, times", text: $draft.unit)
                        .multilineTextAlignment(.trailing)
                        .focused($focus, equals: .unit)
                        .submitLabel(.done)
                        .textInputAutocapitalization(.never)
                }
                .frame(minHeight: 54)
            }
        }
    }

    private var amount: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Text(draft.kind.goalLabel)
                .frame(maxWidth: .infinity, alignment: .leading)
            stepper("minus", label: "Less", by: -1)
            TextField("Goal", value: $draft.goal, format: .number.grouping(.never))
                .font(Theme.Typeface.numeral)
                .monospacedDigit()
                .multilineTextAlignment(.center)
                .keyboardType(.numberPad)
                .focused($focus, equals: .goal)
                .frame(minWidth: 52, maxWidth: 96)
                .fixedSize(horizontal: true, vertical: false)
                .onChange(of: draft.goal) { _, new in draft.goal = min(max(new, lowest), 100_000) }
            stepper("plus", label: "More", by: 1)
        }
        .frame(minHeight: 58)
    }

    private var lowest: Int { draft.kind == .build ? 1 : 0 }

    private func stepper(_ symbol: String, label: String, by delta: Int) -> some View {
        Button {
            focus = nil
            draft.goal = min(max(draft.goal + delta, lowest), 100_000)
        } label: {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .bold))
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .background(Theme.sunken, in: .circle)
        }
        .buttonStyle(PressStyle(depth: 0.88))
        .buttonRepeatBehavior(.enabled)
        .disabled(delta < 0 && draft.goal <= lowest)
        .accessibilityLabel(label)
    }

    private var extras: some View {
        EditorSection(title: "More") {
            VStack(spacing: 0) {
                Toggle("Reminder", isOn: remindsBinding)
                    .frame(minHeight: 54)
                if draft.reminder != nil {
                    DatePicker("Time", selection: $reminderTime, displayedComponents: .hourAndMinute)
                        .frame(minHeight: 54)
                        .transition(reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity))
                }
                Theme.hairline.frame(height: 1)
                Toggle("Ask for a memo when done", isOn: $draft.showsMemo)
                    .frame(minHeight: 54)
                Theme.hairline.frame(height: 1)
                Toggle("Compare with my own weeks", isOn: $draft.inGroup)
                    .frame(minHeight: 54)
            }
            .animation(Motion.unlessReduced(Motion.step, reduceMotion), value: draft.reminder != nil)
        }
    }

    private var remindsBinding: Binding<Bool> {
        Binding(
            isOn: draft.reminder != nil,
            set: { on in
                draft.reminder = on ? ClockTime(date: reminderTime) : nil
                guard on, !model.remindersEnabled else { return }
                Task { reminderPrompt = await ReminderSetup.begin(model: model, context: context) }
            }
        )
    }

    /// What counts as done, in a sentence.
    private var goalHint: String {
        let unit = draft.unit.trimmingCharacters(in: .whitespaces)
        let amount = unit.isEmpty ? draft.goal.formatted() : "\(draft.goal.formatted()) \(unit)"
        if draft.kind == .quit {
            return draft.goal == 0 ? "A day without any is a day of ink." : "A day with at most \(amount) is a day of ink."
        }
        return draft.goal == 1 && unit.isEmpty ? "Once is a full day of ink." : "\(amount) is a full day of ink. Less prints a part."
    }

    private func setKind(_ kind: HabitKind) {
        guard kind != draft.kind else { return }
        if kind == .quit, !model.entitled {
            locked = .quitHabits
            return
        }
        withAnimation(Motion.quick) {
            draft.kind = kind
            draft.goal = kind == .quit ? min(draft.goal, 1) : max(draft.goal, 1)
        }
    }

    private func save() {
        focus = nil
        if let habit {
            draft.apply(to: habit, today: model.today)
            HabitActions.save(context)
            dismiss()
        } else {
            HabitActions.insert(draft.makeHabit(id: sheetID), in: context)
            onSave()
        }
    }
}
