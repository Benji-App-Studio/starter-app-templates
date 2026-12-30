import SwiftData
import SwiftUI

/// A guided journal (gratitude, anxiety, worry): four prompts, one at a time, with "1 of 4" and
/// arrows above the keyboard. Leaving with words written asks first.
struct GuidedJournalView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(AppModel.self) private var model
    @Environment(ToastCenter.self) private var toasts
    let kind: JournalKind
    let entry: JournalEntry?
    let day: Date

    @State private var index = 0
    @State private var answers: [String] = []
    /// The answers as they were when the entry opened.
    @State private var opened: [String] = []
    @State private var confirmsQuit = false
    /// The prompt that has the cursor. Each prompt is its own field, so focus names the prompt.
    @FocusState private var focusedPrompt: Int?
    /// The page is open and the keyboard is up. From then on the cursor moves with the prompt.
    @State private var arrived = false

    var body: some View {
        let prompts = kind.prompts
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .top) {
                CircleIconButton(symbol: "xmark", label: "Close") {
                    if losesWork { confirmsQuit = true } else { dismiss() }
                }
                Spacer()
                VStack(spacing: 2) {
                    Text(kind.title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text((entry?.date ?? DayMath.moment(on: day)).formatted(.dateTime.day().month(.abbreviated).hour().minute()))
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
                Spacer()
                Color.clear.frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
            }
            if prompts.indices.contains(index) && answers.indices.contains(index) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(prompts[index])
                        .font(Theme.Typeface.section)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .ink(prompts[index])
                    TextField(JournalConfig.placeholder, text: $answers[index], axis: .vertical)
                        .font(Theme.Typeface.body)
                        .lineLimit(6...)
                        .focused($focusedPrompt, equals: index)
                        .reveal(1)
                }
                .id(index)
                .onAppear { if arrived { focusedPrompt = index } }
                .transition(.asymmetric(insertion: .identity, removal: AnyTransition(LeaveTransition())))
            }
            Spacer()
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xs)
        .safeAreaInset(edge: .bottom, spacing: 0) { stepper(count: prompts.count) }
        .paperBackground()
        .animation(Motion.respecting(reduceMotion, Motion.step), value: index)
        .sensoryFeedback(.selection, trigger: index)
        .centeredDialog(isPresented: $confirmsQuit, title: entry == nil ? "Leave this entry?" : "Leave without saving?",
                        message: entry == nil ? "What you wrote will be lost." : "Your changes will be lost.",
                        actions: [DialogAction(title: "Keep writing", role: .cancel),
                                  DialogAction(title: "Leave", role: .destructive) { dismiss() }])
        .onAppear {
            answers = entry?.answers ?? []
            while answers.count < prompts.count { answers.append("") }
            opened = answers
        }
        // The old field leaves with a fade and can take the cursor with it. Give the cursor to the
        // new field again when the step has settled, so the keyboard stays up.
        .task(id: index) {
            if arrived { focusedPrompt = index }
            try? await Task.sleep(for: arrived ? .milliseconds(450) : Motion.beforeKeyboard)
            guard !Task.isCancelled else { return }
            arrived = true
            focusedPrompt = index
        }
    }

    /// The bar that rides above the keyboard: back, "1 of 4", and next (or Save on the last prompt).
    private func stepper(count: Int) -> some View {
        HStack {
            arrow("arrow.left", label: "Previous prompt") { move(-1) }
                .opacity(index == 0 ? 0 : 1)
                .disabled(index == 0)
            Spacer()
            Text("\(index + 1) of \(count)")
                .font(Theme.Typeface.subheadline)
                .foregroundStyle(Theme.ink)
                .monospacedDigit()
            Spacer()
            if index + 1 < count {
                arrow("arrow.right", label: "Next prompt") { move(1) }
            } else {
                Button("Save", action: save)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.onAccent)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.arrowButton)
                    .background(Theme.accent, in: .capsule)
                    .buttonStyle(PressStyle())
                    .disabled(!hasWords)
                    .opacity(hasWords ? 1 : Theme.Opacity.disabled)
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.xs)
        .background {
            Rectangle()
                .fill(Theme.card)
                .shadow(color: Theme.shadow, radius: 4, y: -2)
                .ignoresSafeArea(edges: .bottom)
        }
    }

    private func arrow(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(.callout, weight: .bold))
                .foregroundStyle(Theme.onAccent)
                .frame(width: Theme.Size.arrowButton, height: Theme.Size.arrowButton)
                .background(Theme.accent, in: .circle)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }

    private var hasWords: Bool {
        answers.contains { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    private var losesWork: Bool { entry == nil ? hasWords : answers != opened }

    private func move(_ step: Int) {
        index = min(max(index + step, 0), kind.prompts.count - 1)
    }

    private func save() {
        let clean = answers.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        if let entry {
            entry.answers = clean
            toasts.show("Changes Saved")
        } else {
            context.insert(JournalEntry(date: DayMath.moment(on: day), kind: kind, answers: clean))
            toasts.show("Entry saved")
            if DayMath.isSameDay(day, .now) { model.recordActivity() }
        }
        try? context.save()
        dismiss()
    }
}
