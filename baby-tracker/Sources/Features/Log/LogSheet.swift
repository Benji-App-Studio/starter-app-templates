import SwiftData
import SwiftUI

/// The one sheet every log opens in: header, then the kind's form and Notes on cards,
/// then Add Photo and Delete on the paper below. Lists like foods and medicines push inside it.
/// Handles discard, delete, timers that keep running, and read-only mode.
struct LogSheet: View {
    @State private var draft: LogDraft
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var babies: [Baby]
    @State private var confirmsDiscard = false
    @State private var deleted = false
    @State private var showsPlans = false
    @State private var saved = 0
    /// Opened to log something new. A timer saves such an entry as soon as it starts, but Delete stays
    /// hidden: closing keeps the running timer, and the entry is deleted from its card like any other.
    @State private var openedNew: Bool
    @State private var keypad = KeypadModel()
    /// Which way the forms slide when the kind changes.
    @State private var movesOn = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(draft: LogDraft) {
        _draft = State(initialValue: draft)
        _openedNew = State(initialValue: draft.isNew)
    }

    private var baby: Baby? { babies.first { $0.id == draft.profileID } }

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            VStack(spacing: 0) {
                LogSheetHeader(
                    title: draft.kind.title,
                    saveTitle: model.isReadOnly ? "Subscribe" : "Save",
                    canSave: model.isReadOnly || draft.isSaveable,
                    close: close,
                    save: save
                )
                ScrollView {
                    VStack(spacing: Theme.Spacing.md) {
                        if openedNew, siblings.count > 1 {
                            KindSwitch(kinds: siblings, selection: draft.kind, select: turn)
                                // A running timer has saved the entry. The row stays, so nothing moves under the finger.
                                .disabled(!draft.isNew)
                        }
                        ZStack(alignment: .top) {
                            form
                                .id(draft.kind)
                                .transition(TimeSlide(forward: movesOn))
                        }
                        .animation(Motion.reduced(Motion.tab, reduceMotion: reduceMotion), value: draft.kind)
                        if showsNotes {
                            FormGroup { FormField(label: "Notes", text: $draft.notes, lines: 1...12) }
                        }
                        if !model.isReadOnly || draft.photo != nil {
                            PhotoButton(photo: $draft.photo)
                                .padding(.top, Theme.Spacing.xs)
                        }
                        if !openedNew, !draft.isNew, !model.isReadOnly {
                            Button(role: .destructive, action: delete) {
                                Text("Delete entry")
                                    .font(Theme.Typeface.body.weight(.medium))
                                    .foregroundStyle(Theme.destructive)
                                    .frame(minWidth: Theme.Size.minTap * 2, minHeight: Theme.Size.minTap)
                                    .contentShape(.rect)
                            }
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.bottom, Theme.Spacing.section)
                    .disabled(model.isReadOnly)
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .containerBackground(Theme.background, for: .navigation)
            .background(Theme.background)
            .toolbar(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    if keypad.showsVolumeUnit {
                        Picker("Unit", selection: $model.units.volume) {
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
        .alert("Discard changes?", isPresented: $confirmsDiscard) {
            Button("Keep editing", role: .cancel) {}
            Button("Discard", role: .destructive) { dismiss() }
        } message: {
            Text("What you filled in is not saved yet.")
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

    /// The kinds of the same tile that are switched on.
    private var siblings: [LogKind] {
        let card = CardKind.allCases.first { CardKind.quick.contains($0) && $0.kinds.contains(draft.kind) }
        return card?.activities.filter(model.isOn).map(\.kind) ?? []
    }

    private func turn(to kind: LogKind) {
        guard let from = siblings.firstIndex(of: draft.kind), let to = siblings.firstIndex(of: kind), from != to else { return }
        endEditing()
        movesOn = to > from
        // The direction is set before the forms change places, so the old one leaves the right way.
        Task { draft = draft.turned(into: kind) }
    }

    private var showsNotes: Bool { draft.kind != .journal }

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

    private func timerChanged() { commit() }

    private func commit() {
        let entry = draft.commit(in: context)
        if openedNew { model.fresh = entry.id }
        LogBook.settle(entry, context: context, model: model)
    }

    private func close() {
        if draft.hasChanges && !model.isReadOnly { confirmsDiscard = true } else { dismiss() }
    }

    private func save() {
        guard !model.isReadOnly else {
            showsPlans = true
            return
        }
        commit()
        saved += 1
        dismiss()
    }

    private func delete() {
        deleted = true
        if let entry = draft.entry { LogBook.delete(entry, context: context, model: model) }
        dismiss()
    }
}
