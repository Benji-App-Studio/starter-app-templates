import SwiftData
import SwiftUI

/// The task sheet: icon, category and title, when it starts, how many times a day, and on which
/// days. Editing adds Delete Task.
struct TaskEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(ToastCenter.self) private var toasts
    @Environment(\.dynamicTypeSize) private var typeSize
    let mode: TaskEditorMode
    /// Runs after a save, so Add New Task can close too.
    var saved: () -> Void = {}

    @State private var title = ""
    @State private var startDate = Date.now
    @State private var timesPerDay = 1
    @State private var daily = true
    @State private var days: Set<Int> = Set(1...7)
    @State private var picksDate = false
    @State private var confirmsDelete = false

    /// Calendar weekdays (1 = Sunday) from the first day of the week here, as the week on Home.
    private let weekdays = DayMath.weekdays

    var body: some View {
        NavigationStack {
            Form {
                Group {
                    Section {
                        VStack(spacing: Theme.Spacing.xs) {
                            Image(systemName: symbol)
                                .font(.system(.title3, weight: .semibold))
                                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                                .foregroundStyle(tint.ink)
                                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                                .background(tint.fill, in: .rect(cornerRadius: Theme.Radius.small))
                            Text("\(category):")
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.secondary)
                            if isCustom {
                                TextField("Task name", text: $title)
                                    .font(Theme.Typeface.section)
                                    .multilineTextAlignment(.center)
                            } else {
                                Text(title)
                                    .font(Theme.Typeface.section)
                                    .foregroundStyle(Theme.ink)
                                    .multilineTextAlignment(.center)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .listRowBackground(Color.clear)
                    }
                    if !mode.isEditing {
                        Section("Start on") {
                            Button {
                                withAnimation(Motion.quick) { picksDate.toggle() }
                            } label: {
                                HStack(spacing: Theme.Spacing.sm) {
                                    if !typeSize.isAccessibilitySize {
                                        Image(systemName: "calendar")
                                            .foregroundStyle(Theme.accent)
                                    }
                                    // The short date at accessibility sizes, so no word breaks mid-way.
                                    Text(startDate.formatted(date: typeSize.isAccessibilitySize ? .abbreviated : .complete,
                                                             time: .omitted))
                                        .foregroundStyle(Theme.ink)
                                        .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
                                        .minimumScaleFactor(typeSize.isAccessibilitySize ? 1 : 0.8)
                                        .multilineTextAlignment(.leading)
                                    Spacer()
                                    Image(systemName: "chevron.down")
                                        .font(.system(.footnote, weight: .semibold))
                                        .rotationEffect(.degrees(picksDate ? 180 : 0))
                                        .foregroundStyle(Theme.ink)
                                }
                            }
                            if picksDate {
                                DatePicker("Start on", selection: $startDate, displayedComponents: .date)
                                    .datePickerStyle(.wheel)
                                    .labelsHidden()
                            }
                        }
                    }
                    Section("Repeat") {
                        // At accessibility sizes the stepper moves under its label, so the words never break.
                        let rowLayout = typeSize.isAccessibilitySize
                            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.sm))
                            : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
                        rowLayout {
                            HStack(spacing: Theme.Spacing.sm) {
                                Image(systemName: "number")
                                    .foregroundStyle(Theme.accent)
                                Text("Times Per Day")
                                    .foregroundStyle(Theme.ink)
                            }
                            Spacer(minLength: 0)
                            HStack(spacing: Theme.Spacing.sm) {
                                stepButton("minus", tint: Theme.fill, ink: Theme.secondary, label: "Fewer times") {
                                    timesPerDay = max(1, timesPerDay - 1)
                                }
                                .disabled(timesPerDay <= 1)
                                Text("\(timesPerDay)")
                                    .font(Theme.Typeface.headline)
                                    .monospacedDigit()
                                    .foregroundStyle(Theme.ink)
                                    .contentTransition(.numericText())
                                    .frame(minWidth: Theme.Spacing.lg)
                                stepButton("plus", tint: Theme.accent.opacity(0.14), ink: Theme.accent, label: "More times") {
                                    timesPerDay = min(RoutineConfig.maxTimesPerDay, timesPerDay + 1)
                                }
                                .disabled(timesPerDay >= RoutineConfig.maxTimesPerDay)
                            }
                        }
                        .animation(Motion.quick, value: timesPerDay)
                        .sensoryFeedback(.selection, trigger: timesPerDay)
                        .accessibilityElement(children: .contain)
                    }
                    Section("Active days") {
                        HStack(spacing: Theme.Spacing.sm) {
                            Image(systemName: "arrow.2.squarepath")
                                .foregroundStyle(Theme.accent)
                            Text(daily ? "Every day" : "Custom days")
                                .foregroundStyle(Theme.ink)
                            Spacer()
                            Button { daily = true; days = Set(1...7) } label: {
                                Text("Daily")
                                    .font(Theme.Typeface.captionBold)
                                    .foregroundStyle(daily ? Theme.accent : Theme.secondary)
                                    .lineLimit(1)
                                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                                    .padding(.horizontal, Theme.Spacing.sm)
                                    .frame(minHeight: Theme.Size.dayChip)
                                    .background(daily ? Theme.accent.opacity(0.14) : Theme.fill, in: .capsule)
                            }
                            .buttonStyle(.plain)
                            .fixedSize()
                            .accessibilityAddTraits(daily ? .isSelected : [])
                        }
                        HStack(spacing: Theme.Spacing.xxs) {
                            ForEach(weekdays, id: \.self) { day in
                                let isOn = daily || days.contains(day)
                                Button { pick(day) } label: {
                                    Text(DayMath.calendar.veryShortStandaloneWeekdaySymbols[day - 1])
                                        .font(Theme.Typeface.captionBold)
                                        .foregroundStyle(isOn ? Theme.accent : Theme.secondary)
                                        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                                        .frame(width: Theme.Size.dayChip, height: Theme.Size.dayChip)
                                        .background(isOn ? Theme.accent.opacity(0.14) : Theme.fill, in: .circle)
                                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                                        .contentShape(.rect)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(DayMath.calendar.weekdaySymbols[day - 1])
                                .accessibilityAddTraits(isOn ? .isSelected : [])
                            }
                        }
                        .sensoryFeedback(.selection, trigger: days)
                        .sensoryFeedback(.selection, trigger: daily)
                    }
                    if mode.isEditing {
                        Section {
                            Button { confirmsDelete = true } label: {
                                Label {
                                    Text("Delete Task").foregroundStyle(Theme.ink)
                                } icon: {
                                    Image(systemName: "trash").foregroundStyle(Theme.danger)
                                }
                            }
                        }
                    }
                }
                .listRowBackground(Theme.card)
            }
            .scrollContentBackground(.hidden)
            .paperBackground()
            .animation(Motion.quick, value: daily)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .fontWeight(.semibold)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(mode.isEditing ? "Save" : "Add", action: save)
                        .disabled(!canSave)
                }
            }
            .centeredDialog(isPresented: $confirmsDelete, title: "Delete this task?",
                            message: "It'll be removed from your routine, but your past progress stays saved.",
                            actions: [DialogAction(title: "Cancel", role: .cancel),
                                      DialogAction(title: "Delete", role: .destructive, action: delete)])
            .onAppear(perform: load)
        }
    }

    private var isCustom: Bool {
        switch mode {
        case .custom: true
        case .pick: false
        case .edit(let task): task.category == RoutineConfig.customCategory
        }
    }

    private var category: String {
        switch mode {
        case .pick(let pick): pick.category
        case .custom: RoutineConfig.customCategory
        case .edit(let task): task.category
        }
    }

    private var symbol: String {
        switch mode {
        case .pick(let pick): pick.symbol
        case .custom: RoutineConfig.customSymbol
        case .edit(let task): task.symbol
        }
    }

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty && (daily || !days.isEmpty)
    }

    /// A day tapped while Daily is on turns that day off and switches to Custom.
    private func pick(_ day: Int) {
        if daily {
            daily = false
            days = Set(1...7)
        }
        if days.contains(day) { days.remove(day) } else { days.insert(day) }
        if days.count == 7 { daily = true }
    }

    private var tint: (fill: Color, ink: Color) {
        switch mode {
        case .pick(let pick): pick.action.tint
        case .custom: RoutineAction.check.tint
        case .edit(let task): task.action.tint
        }
    }

    private func stepButton(_ symbol: String, tint: Color, ink: Color, label: String,
                            action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(.caption, weight: .bold))
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                .foregroundStyle(ink)
                .frame(width: Theme.Size.stepCircle, height: Theme.Size.stepCircle)
                .background(tint, in: .circle)
                .frame(width: Theme.Size.tapTarget - 8, height: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private func load() {
        switch mode {
        case .pick(let pick): title = pick.title
        case .custom(let text): title = text
        case .edit(let task):
            title = task.title
            startDate = task.startDate
            timesPerDay = task.timesPerDay
            days = Set(task.activeDays)
            daily = task.activeDays.count == 7
        }
    }

    private func save() {
        let activeDays = daily ? Array(1...7) : days.sorted()
        let name = title.trimmingCharacters(in: .whitespaces)
        switch mode {
        case .edit(let task):
            task.title = name
            task.startDate = startDate
            task.timesPerDay = timesPerDay
            task.activeDays = activeDays
            toasts.show("Changes Saved")
        case .pick(let pick):
            context.insert(RoutineTask(title: name, category: pick.category, action: pick.action, symbol: pick.symbol,
                                       startDate: startDate, timesPerDay: timesPerDay, activeDays: activeDays))
            toasts.show("Routine updated")
        case .custom:
            context.insert(RoutineTask(title: name, category: RoutineConfig.customCategory, action: .check,
                                       symbol: RoutineConfig.customSymbol, startDate: startDate,
                                       timesPerDay: timesPerDay, activeDays: activeDays))
            toasts.show("Routine updated")
        }
        // Write now: a task must not be lost when the app is closed a moment later.
        try? context.save()
        dismiss()
        saved()
    }

    private func delete() {
        if case .edit(let task) = mode {
            RoutineLogger.delete(task, in: context)
            toasts.show("Routine updated")
        }
        dismiss()
    }
}
