import SwiftData
import SwiftUI

/// The full-screen log: one question per screen with a progress bar, back and next at the bottom,
/// and a summary to confirm. Closing part way offers to save and continue later.
struct LogFlowView: View {
    let request: LogRequest

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Attack.start, order: .reverse) private var attacks: [Attack]

    @State private var draft = LogDraft(attack: nil)
    @State private var index = 0
    @State private var showsSummary = false
    @State private var forward = true
    @State private var loaded = false
    @State private var confirmsClose = false
    @State private var confirmsDelete = false
    @State private var arranging: ItemKind?
    @State private var adding: ItemKind?
    @State private var editsScreens = false
    @State private var saved = 0
    @FocusState private var typing: Bool

    private var steps: [LogStep] { model.visibleSteps }
    private var step: LogStep { steps[min(index, steps.count - 1)] }
    /// The last record other than this one, for "Copy from last record".
    private var previous: Attack? { attacks.first { $0.id != draft.attackID } }

    var body: some View {
        VStack(spacing: 0) {
            LogHeader(title: showsSummary ? "Summary" : step.title,
                      position: showsSummary ? steps.count : index + 1,
                      total: steps.count,
                      onClose: close) {
                menu
            }
            ZStack {
                if showsSummary {
                    LogSummaryView(draft: draft, onEdit: jump, onDelete: { confirmsDelete = true },
                                   onDuplicate: duplicate, onChooseScreens: { editsScreens = true })
                        .transition(Motion.pageTransition(forward: forward, reduceMotion: reduceMotion))
                } else {
                    stepView
                        .id(step)
                        .transition(Motion.pageTransition(forward: forward, reduceMotion: reduceMotion))
                }
            }
            .frame(maxHeight: .infinity)
            .clipped()
            if !typing {
                LogFooter(canGoBack: index > 0 || showsSummary,
                          middle: middleTitle,
                          nextTitle: showsSummary ? "Save" : nil,
                          nextEnabled: draft.endIsValid,
                          onBack: back, onMiddle: middleAction, onNext: next)
                    .transition(.opacity)
            }
        }
        .background(Theme.background.ignoresSafeArea())
        .animation(Motion.screen, value: index)
        .animation(Motion.screen, value: showsSummary)
        .animation(Motion.quick, value: typing)
        .sensoryFeedback(.impact(weight: .light), trigger: index)
        .sensoryFeedback(.success, trigger: saved)
        .confirmationDialog("Close this record?", isPresented: $confirmsClose, titleVisibility: .visible) {
            Button("Save and continue later") { saveForLater() }
            Button("Discard changes", role: .destructive) { dismiss() }
            Button("Keep logging", role: .cancel) {}
        } message: {
            Text("You can finish it from Home or Records.")
        }
        .confirmationDialog("Delete this record?", isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button("Delete record", role: .destructive, action: delete)
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This cannot be undone.")
        }
        .sheet(item: $arranging) { kind in
            ArrangeItemsSheet(kind: kind)
        }
        .sheet(item: $adding) { kind in
            AddItemSheet(kind: kind)
        }
        .sheet(isPresented: $editsScreens) {
            NavigationStack { RecordScreensView() }
        }
        .onAppear(perform: load)
    }

    @ViewBuilder
    private var stepView: some View {
        switch step {
        case .time: TimeStep(draft: draft)
        case .pain: PainStep(draft: draft)
        case .location: LocationStep(draft: draft)
        case .symptoms, .triggers, .medication:
            if let kind = step.itemKind { ItemStep(kind: kind, draft: draft) }
        case .reliefs: ReliefStep(draft: draft)
        case .notes: NotesStep(draft: draft, focused: $typing)
        }
    }

    @ViewBuilder
    private var menu: some View {
        if let previous, draft.isNew {
            Button("Copy from last record", systemImage: "doc.on.doc") {
                draft.copyDetails(from: previous)
            }
        }
        if !showsSummary, let kind = step.itemKind {
            Button("Add a \(kind.singular)", systemImage: "plus") { adding = kind }
            Button("Arrange and hide items", systemImage: "arrow.up.arrow.down") { arranging = kind }
        }
        if !showsSummary, step.canHide {
            Button("Stop asking this", systemImage: "eye.slash") { hideCurrentStep() }
        }
        Button("Choose what you track", systemImage: "slider.horizontal.3") { editsScreens = true }
    }

    private var middleTitle: String? {
        if showsSummary { return nil }
        if step == .time { return draft.isOngoing && draft.isNew ? "Save for now" : nil }
        return index == steps.count - 1 ? "Review" : "Skip"
    }

    // MARK: Navigation

    private func load() {
        guard !loaded else { return }
        loaded = true
        if request.attackID == nil, let start = request.start {
            draft.start = min(start, .now)
        }
        if let id = request.attackID, let attack = LogDraft.fetch(id, in: context) {
            draft = LogDraft(attack: attack)
            if request.showSummary {
                showsSummary = true
            } else if let raw = request.step?.rawValue ?? attack.resumeStep,
                      let step = LogStep(rawValue: raw), let position = steps.firstIndex(of: step) {
                index = position
            }
        }
    }

    private func next() {
        forward = true
        if showsSummary {
            save()
        } else if index < steps.count - 1 {
            index += 1
        } else {
            showsSummary = true
        }
    }

    private func back() {
        forward = false
        if showsSummary {
            showsSummary = false
            index = steps.count - 1
        } else if index > 0 {
            index -= 1
        }
    }

    private func middleAction() {
        if step == .time {
            save()
        } else {
            next()
        }
    }

    private func jump(to target: LogStep) {
        guard let position = steps.firstIndex(of: target) else { return }
        forward = false
        showsSummary = false
        index = position
    }

    private func hideCurrentStep() {
        let current = step
        model.hiddenSteps.insert(current)
        index = min(index, steps.count - 1)
    }

    private func close() {
        if draft.hasContent || !draft.isNew {
            confirmsClose = true
        } else {
            dismiss()
        }
    }

    // MARK: Saving

    private func save() {
        let attack = draft.save(in: context)
        schedule(attack)
        saved += 1
        dismiss()
    }

    private func saveForLater() {
        let attack = draft.save(in: context, resumeStep: showsSummary ? nil : step)
        schedule(attack)
        dismiss()
    }

    private func duplicate() {
        let copy = Attack(start: .now, pain: draft.pain, painZones: draft.zones.map(\.rawValue),
                          symptoms: draft.symptoms, triggers: draft.triggers,
                          medications: draft.medications.map { MedTaken(item: $0.item, amount: $0.amount, takenAt: .now) },
                          reliefs: draft.reliefs.map { ReliefTried(item: $0.item) },
                          answeredNone: draft.answeredNone.map(\.rawValue))
        context.insert(copy)
        try? context.save()
        draft = LogDraft(attack: copy)
        forward = true
        showsSummary = false
        index = 0
    }

    private func delete() {
        if let id = draft.attackID, let attack = LogDraft.fetch(id, in: context) {
            context.delete(attack)
            try? context.save()
            Task { await Reminders.cancel(attackID: id) }
        }
        dismiss()
    }

    private func schedule(_ attack: Attack) {
        let snapshot = AttackSnapshot(attack)
        let settings = model.reminders
        Task { await Reminders.schedule(for: snapshot, settings: settings) }
    }
}
