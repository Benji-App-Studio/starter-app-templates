import SwiftData
import SwiftUI

/// The one sheet every log opens in: tinted header, then one white ledger (the kind's form and Notes),
/// then Add Photo and Delete on the paper below. Lists like foods and medicines push inside it.
/// Handles discard, delete, the first-save trial notice, timers that keep running, and read-only mode.
struct LogSheet: View {
    @State private var draft: LogDraft
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var babies: [Baby]
    @State private var confirmsDiscard = false
    @State private var confirmsDelete = false
    @State private var deleted = false
    @State private var showsTrialStarted = false
    @State private var showsPlans = false
    @State private var saved = 0
    /// Opened to log something new. A timer saves such an entry as soon as it starts, but Delete stays
    /// hidden: closing keeps the running timer, and the entry is deleted from its card like any other.
    @State private var openedNew: Bool
    @State private var keypad = KeypadModel()

    init(draft: LogDraft) {
        _draft = State(initialValue: draft)
        _openedNew = State(initialValue: draft.isNew)
    }

    private var baby: Baby? { babies.first { $0.id == draft.profileID } }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                LogSheetHeader(
                    title: draft.kind.title,
                    tint: draft.kind.tint,
                    saveTitle: model.isReadOnly ? "Subscribe" : "Save",
                    canSave: model.isReadOnly || draft.isSaveable,
                    close: close,
                    save: save
                )
                ScrollView {
                    VStack(spacing: Theme.Spacing.lg) {
                        // Overlapping by a point lets the form's last hairline and Notes' first one coincide.
                        VStack(spacing: -1) {
                            form
                            if showsNotes {
                                FormGroup { NotesField(text: $draft.notes) }
                            }
                        }
                        PhotoButton(photo: $draft.photo)
                            .padding(.top, Theme.Spacing.xs)
                        if !openedNew && !draft.isNew {
                            Button(role: .destructive) { confirmsDelete = true } label: {
                                Text("Delete")
                                    .font(Theme.Typeface.body.weight(.medium))
                                    .foregroundStyle(Theme.destructive)
                                    .frame(minWidth: Theme.Size.minTap * 2, minHeight: Theme.Size.minTap)
                                    .contentShape(.rect)
                            }
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.bottom, Theme.Spacing.section)
                    .environment(\.formBleeds, true)
                    .disabled(model.isReadOnly)
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .background(Theme.background)
            .toolbar(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    if keypad.showsVolumeUnit {
                        Picker("Unit", selection: volumeUnit) {
                            ForEach(VolumeUnit.allCases.reversed()) { Text($0.title).tag($0) }
                        }
                        .pickerStyle(.segmented)
                        .fixedSize()
                    }
                    Spacer()
                    Button("Done", action: endEditing)
                        .fontWeight(.medium)
                }
            }
            .environment(keypad)
        }
        .interactiveDismissDisabled(draft.hasChanges)
        .alert("Discard Changes", isPresented: $confirmsDiscard) {
            Button("Cancel", role: .cancel) {}
            Button("Discard", role: .destructive) { dismiss() }
        } message: {
            Text("Do you want to discard these changes?")
        }
        .alert("Delete", isPresented: $confirmsDelete) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive, action: delete)
        } message: {
            Text("Do you want to delete this entry?")
        }
        .sheet(isPresented: $showsTrialStarted, onDismiss: { dismiss() }) {
            TrialStartedSheet()
        }
        .sheet(isPresented: $showsPlans) {
            PlansView()
        }
        .sensoryFeedback(.success, trigger: saved)
        .sensoryFeedback(.warning, trigger: deleted) { _, new in new }
    }

    @ViewBuilder
    private var form: some View {
        switch draft.kind {
        case .breastfeed:
            BreastfeedForm(draft: draft, previousSide: previousSide, timerChanged: timerChanged)
        case .bottle:
            BottleForm(draft: draft, lastAmountML: lastAmount)
        case .combo:
            ComboForm(draft: draft, previousSide: previousSide, lastAmountML: lastAmount, timerChanged: timerChanged)
        case .solids:
            SolidsForm(draft: draft)
        case .pump:
            PumpForm(draft: draft, timerChanged: timerChanged)
        case .diaper:
            DiaperForm(draft: draft)
        case .sleep, .parentSleep:
            SleepForm(draft: draft, timerChanged: timerChanged)
        case .routine:
            RoutineForm(draft: draft, options: BabyRoutine.allCases)
        case .parentRoutine:
            RoutineForm(draft: draft, options: ParentRoutine.allCases)
        case .first:
            FirstForm(draft: draft)
        case .growth:
            GrowthForm(draft: draft)
        case .milestone:
            MilestoneForm(draft: draft, birthDate: baby?.birthDate)
        case .medical:
            MedicalForm(draft: draft)
        case .parentHealth:
            MedicalForm(draft: draft, showsSymptoms: true)
        case .vaccine:
            VaccineForm(draft: draft)
        case .hydration:
            HydrationForm(draft: draft, lastAmountML: lastAmount)
        case .nutrition:
            NutritionForm(draft: draft)
        case .mood:
            MoodForm(draft: draft)
        case .journal:
            JournalForm(draft: draft)
        }
    }

    private var showsNotes: Bool { draft.kind != .journal }

    private var volumeUnit: Binding<VolumeUnit> {
        Binding { model.volumeUnit } set: { model.volumeUnit = $0 }
    }

    private func endEditing() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    // MARK: Lookups from earlier entries

    private func latest(_ kinds: [LogKind]) -> LogEntry? {
        let profile = draft.profileID
        let raws = kinds.map(\.rawValue)
        let current = draft.entry?.id
        var descriptor = FetchDescriptor<LogEntry>(
            predicate: #Predicate { $0.profileID == profile && raws.contains($0.kindRaw) },
            sortBy: [SortDescriptor(\.start, order: .reverse)]
        )
        descriptor.fetchLimit = 6
        return (try? context.fetch(descriptor))?.first { $0.id != current }
    }

    private var previousSide: Side? { latest([.breastfeed, .combo])?.lastSide }

    private var lastAmount: Double? {
        switch draft.kind {
        case .hydration: latest([.hydration])?.amountML
        default: latest([.bottle, .combo])?.amountML
        }
    }

    // MARK: Actions

    private func timerChanged() {
        let entry = draft.commit(in: context)
        if entry.isRunning {
            Notifications.scheduleTimerCheck(for: entry, owner: draft.kind.isParent || baby == nil ? "Your" : "\(baby?.name ?? "")'s")
        } else {
            Notifications.cancelTimerCheck(for: entry)
        }
    }

    private func close() {
        if draft.hasChanges && !model.isReadOnly { confirmsDiscard = true } else { dismiss() }
    }

    private func save() {
        guard !model.isReadOnly else {
            showsPlans = true
            return
        }
        let entry = draft.commit(in: context)
        if !entry.isRunning { Notifications.cancelTimerCheck(for: entry) }
        saved += 1
        if draft.kind.isFeed || draft.kind == .pump || draft.kind == .sleep {
            Task { await ReminderScheduler.reschedule(context: context) }
        }
        if model.startTrialIfNeeded() {
            showsTrialStarted = true
        } else {
            dismiss()
        }
    }

    private func delete() {
        deleted = true
        if let entry = draft.entry {
            Notifications.cancelTimerCheck(for: entry)
            context.delete(entry)
            try? context.save()
        }
        dismiss()
    }
}
