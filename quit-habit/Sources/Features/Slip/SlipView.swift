import SwiftData
import SwiftUI

/// Logging a slip: the run is kept in history and a fresh counter starts, but only after a
/// deliberate hold, and the Counter screen offers Undo right after. "Keep counting" leaves
/// everything as it was.
struct SlipView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let attempt: Attempt
    let onRestart: (RestartUndo) -> Void
    @State private var note = ""
    @State private var didReset = false
    @State private var saveFailed = false
    @FocusState private var noteFocused: Bool

    private static let noteLimit = 200

    private var noteMessage: String {
        note.count >= Self.noteLimit
            ? "That is the limit, \(Self.noteLimit) characters."
            : "Only you see this, in History. \(note.count) of \(Self.noteLimit) characters."
    }

    var body: some View {
        let profile = model.profile
        let now = Date.now
        VStack(spacing: 0) {
            HStack {
                Spacer()
                IconButton(title: "Close", systemImage: "xmark", action: close)
            }
            .padding(.horizontal, Theme.Spacing.xs)
            .padding(.top, Theme.Spacing.xs)

            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text("A slip, not the end")
                            .font(Theme.Typeface.display)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text("Slips happen on the way for a lot of people. Restarting starts a new counter from now. This run moves to History with its time, money and milestones, and it still counts in your totals.")
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.secondary)
                    }
                    RunSummary(
                        savings: attempt.savings(at: now),
                        reached: MilestoneProgress(startedAt: attempt.startedAt, now: now).reached,
                        habit: profile.habit.habit,
                        currency: profile.currency
                    )
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text("What happened? (optional)")
                            .font(Theme.Typeface.labelStrong)
                            .foregroundStyle(Theme.ink)
                        TextField("A rough day at work, a drink with friends…", text: $note, axis: .vertical)
                            .font(Theme.Typeface.body)
                            .lineLimit(3...6)
                            .focused($noteFocused)
                            .padding(Theme.Spacing.md)
                            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                            .overlay {
                                RoundedRectangle(cornerRadius: Theme.Radius.control)
                                    .strokeBorder(noteFocused ? Theme.accent : Theme.hairline, lineWidth: noteFocused ? Theme.Stroke.selected : Theme.Stroke.hairline)
                            }
                            .animation(Motion.quick, value: noteFocused)
                            .accessibilityLabel("What happened, optional")
                            .onChange(of: note) { _, new in
                                if new.count > Self.noteLimit { note = String(new.prefix(Self.noteLimit)) }
                            }
                        FieldMessage(text: noteMessage)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.basedOnSize)

            VStack(spacing: Theme.Spacing.xs) {
                if saveFailed {
                    FieldMessage(text: CounterStore.saveFailedMessage, isProblem: true)
                }
                HoldToConfirm(
                    title: "Hold to restart the counter",
                    spokenTitle: "Restart the counter",
                    keepHoldingTitle: "Keep holding to restart",
                    confirmTitle: "Restart the counter?",
                    confirmMessage: "This run stays in History with its time, money and milestones. You can undo right after.",
                    confirmButton: "Restart",
                    isBusy: didReset,
                    onConfirm: reset
                )
                QuietButton(title: "Keep counting", action: close)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .padding(.bottom, Theme.Spacing.xxs)
        }
        .background(Theme.background)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done", action: hideKeyboard)
            }
        }
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(Theme.Radius.card)
        .interactiveDismissDisabled(didReset)
        .sensoryFeedback(.warning, trigger: didReset) { _, new in new }
    }

    private func reset() {
        guard !didReset else { return }
        do {
            let fresh = try CounterStore.logSlip(ending: attempt, note: note, profile: model.profile, in: context)
            didReset = true
            onRestart(RestartUndo(ended: attempt, started: fresh))
            dismiss()
        } catch {
            saveFailed = true
        }
    }

    private func hideKeyboard() {
        noteFocused = false
    }

    private func close() {
        dismiss()
    }
}
