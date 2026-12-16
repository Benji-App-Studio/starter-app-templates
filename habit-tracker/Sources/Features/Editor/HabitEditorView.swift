import SwiftData
import SwiftUI

/// Creating or editing a habit: icon and name, color, Build or Quit, the goal, the days, the time of
/// day, a reminder, the memo prompt and the Group race. Quit habits are Pro.
struct HabitEditorView: View {
    private let habit: Habit?
    private let onSave: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var draft: HabitDraft
    @State private var pickingIcon = false
    @State private var reminderPrompt: ReminderPromptMode?
    @State private var kind: HabitKind
    @State private var remindOn: Bool
    @State private var reminderTime: Date
    @State private var showsPaywall = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(preset: HabitPreset?, onSave: @escaping () -> Void) {
        habit = nil
        self.onSave = onSave
        let draft = preset.map(HabitDraft.init(preset:)) ?? HabitDraft()
        _draft = State(initialValue: draft)
        _kind = State(initialValue: draft.kind)
        _remindOn = State(initialValue: false)
        _reminderTime = State(initialValue: ClockTime(hour: 9, minute: 0).date())
    }

    init(habit: Habit) {
        self.habit = habit
        onSave = {}
        let draft = HabitDraft(habit: habit)
        _draft = State(initialValue: draft)
        _kind = State(initialValue: draft.kind)
        _remindOn = State(initialValue: draft.reminder != nil)
        _reminderTime = State(initialValue: (draft.reminder ?? ClockTime(hour: 9, minute: 0)).date())
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                identity
                colors
                goal
                schedule
                extras
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollDismissesKeyboard(.interactively)
        // Toggles, steppers and the date picker take the habit's color, as the page it opens will.
        .tint(draft.color.solid)
        .background {
            LinearGradient(colors: [draft.color.tint, Theme.background], startPoint: .top, endPoint: .center)
                .ignoresSafeArea()
        }
        .animation(Motion.unlessReduced(Motion.quick, reduceMotion), value: draft.goal)
        .animation(Motion.quick, value: draft.color)
        .sensoryFeedback(.selection, trigger: draft.color)
        .sensoryFeedback(.selection, trigger: draft.icon)
        .sensoryFeedback(.selection, trigger: kind)
        .sensoryFeedback(.selection, trigger: draft.time)
        .sensoryFeedback(trigger: draft.goal) { old, new in new > old ? .increase : .decrease }
        .navigationTitle(habit == nil ? "New Habit" : "Edit Habit")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if habit != nil {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryButton(title: "Save", isEnabled: draft.isValid, color: draft.color.solid, action: save)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.background)
        }
        .sheet(isPresented: $pickingIcon) {
            IconPicker(selection: $draft.icon, color: draft.color)
        }
        .sheet(item: $reminderPrompt) { mode in
            ReminderPromptSheet(mode: mode)
        }
        .localPaywall(isPresented: $showsPaywall)
    }

    private var identity: some View {
        HStack(spacing: Theme.Spacing.md) {
            Button { pickingIcon = true } label: {
                Image(draft.icon)
                    .resizable()
                    .scaledToFit()
                    .padding(Theme.Spacing.sm)
                    .frame(width: Theme.Size.habitIconLarge + Theme.Spacing.md, height: Theme.Size.habitIconLarge + Theme.Spacing.md)
                    .background(draft.color.tint, in: .rect(cornerRadius: Theme.Radius.control))
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Change icon")
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                TextField("Habit name", text: $draft.name)
                    .font(Theme.Typeface.heading)
                    .submitLabel(.done)
                Divider()
                TextField("Description (optional)", text: $draft.note)
                    .font(Theme.Typeface.callout)
            }
        }
        .card()
    }

    private var colors: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Color").font(Theme.Typeface.bodyStrong).foregroundStyle(Theme.ink)
            HStack(spacing: 0) {
                ForEach(HabitColor.allCases) { color in
                    Button { draft.color = color } label: {
                        Circle()
                            .fill(color.fill)
                            .frame(width: Theme.Size.swatch, height: Theme.Size.swatch)
                            .overlay {
                                if draft.color == color {
                                    Circle().stroke(color.solid, lineWidth: Theme.Line.selection)
                                        .padding(-Theme.Spacing.xxs)
                                }
                            }
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                            .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel(color.name)
                    .accessibilityAddTraits(draft.color == color ? .isSelected : [])
                }
            }
        }
        .card()
    }

    private var goal: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Picker("Type", selection: $kind) {
                ForEach(HabitKind.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            .onChange(of: kind) { _, new in setKind(new) }
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Stepper(value: $draft.goal, in: (draft.kind == .build ? 1 : 0)...100_000) {
                    HStack {
                        Text(draft.kind.goalLabel).font(Theme.Typeface.bodyStrong).foregroundStyle(Theme.ink)
                        Spacer()
                        Text(draft.goal, format: .number).font(Theme.Typeface.bodyStrong).monospacedDigit()
                            .foregroundStyle(draft.color.solid)
                            .contentTransition(.numericText(value: Double(draft.goal)))
                    }
                }
                Text(goalHint)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.streak)
                    .fixedSize(horizontal: false, vertical: true)
                    .contentTransition(.numericText(value: Double(draft.goal)))
            }
            HStack {
                Text("Unit").font(Theme.Typeface.bodyStrong).foregroundStyle(Theme.ink)
                TextField("times, glasses, min", text: $draft.unit)
                    .multilineTextAlignment(.trailing)
                    .font(Theme.Typeface.body)
            }
            .frame(minHeight: Theme.Size.tapTarget)
        }
        .card()
    }

    private var schedule: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Repeat").font(Theme.Typeface.bodyStrong).foregroundStyle(Theme.ink)
            HStack(spacing: Theme.Spacing.xxs) {
                ForEach(Weekdays.weekOrder, id: \.self) { day in
                    let on = draft.days.contains(day)
                    Button {
                        if on { draft.days.remove(day) } else { draft.days.insert(day) }
                    } label: {
                        Text(Weekdays.letter(day))
                            .font(Theme.Typeface.captionStrong)
                            .foregroundStyle(on ? Theme.onAccent : draft.color.solid.opacity(0.7))
                            .frame(width: Theme.Size.dayCircle + Theme.Spacing.xxs, height: Theme.Size.dayCircle + Theme.Spacing.xxs)
                            .background(on ? draft.color.solid : draft.color.tint, in: .circle)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                            .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel(Weekdays.full(day))
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
            Text(draft.days.isEmpty ? "Pick at least one day" : Weekdays.describe(draft.days))
                .font(Theme.Typeface.caption)
                .foregroundStyle(draft.days.isEmpty ? Theme.danger : Theme.secondary)
            Divider()
            Text("Time of day").font(Theme.Typeface.bodyStrong).foregroundStyle(Theme.ink)
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(TimeOfDay.allCases) { time in
                    let on = draft.time == time
                    Button { draft.time = time } label: {
                        Text(time.title)
                            .font(Theme.Typeface.captionStrong)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .foregroundStyle(on ? Theme.onAccent : draft.color.solid.opacity(0.7))
                            .padding(.horizontal, Theme.Spacing.xs)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget - Theme.Spacing.sm)
                            .background(on ? draft.color.solid : draft.color.tint, in: .capsule)
                            .frame(minHeight: Theme.Size.tapTarget)
                            .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
            .animation(Motion.quick, value: draft.time)
        }
        .card()
    }

    private var extras: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Toggle("Reminder", isOn: $remindOn)
                .onChange(of: remindOn) { _, on in setReminder(on) }
            if remindOn {
                DatePicker("Time", selection: $reminderTime, displayedComponents: .hourAndMinute)
                    .onChange(of: reminderTime) { _, time in draft.reminder = ClockTime(date: time) }
            }
            Divider()
            Toggle("Ask for a memo when done", isOn: $draft.showsMemo)
            Divider()
            Toggle("Race my past self in Group", isOn: $draft.inGroup)
        }
        .font(Theme.Typeface.bodyStrong)
        .foregroundStyle(Theme.ink)
        .card()
    }

    /// The orange line under the goal, spelling out what counts as done.
    private var goalHint: String {
        let unit = draft.unit.trimmingCharacters(in: .whitespaces)
        let amount = unit.isEmpty ? "\(draft.goal)" : "\(draft.goal) \(unit)"
        let days = draft.days.count == 7 ? "each day" : "on each chosen day"
        return draft.kind == .build ? "*Complete \(amount) \(days)" : "*Don't exceed \(amount) \(days)"
    }

    private func setKind(_ new: HabitKind) {
        if new == .quit, draft.kind != .quit, !model.entitled {
            kind = draft.kind
            showsPaywall = true
            return
        }
        draft.kind = new
        if new == .quit { draft.goal = min(draft.goal, 1) }
    }

    private func setReminder(_ on: Bool) {
        draft.reminder = on ? ClockTime(date: reminderTime) : nil
        guard on, !model.remindersEnabled else { return }
        Task { reminderPrompt = await ReminderSetup.begin(model: model, context: context) }
    }

    private func save() {
        if let habit {
            draft.apply(to: habit)
            HabitActions.save(habit, remindersEnabled: model.remindersEnabled, in: context)
            dismiss()
        } else {
            HabitActions.insert(draft.makeHabit(), remindersEnabled: model.remindersEnabled, in: context)
            onSave()
        }
    }
}
