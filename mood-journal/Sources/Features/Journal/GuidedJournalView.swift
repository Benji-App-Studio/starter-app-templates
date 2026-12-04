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

    @State private var index = 0
    @State private var answers: [String] = []
    @State private var confirmsQuit = false
    @FocusState private var focused: Bool

    var body: some View {
        let prompts = kind.prompts
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack {
                CircleIconButton(symbol: "xmark", label: "Close") {
                    if hasWords && entry == nil { confirmsQuit = true } else { dismiss() }
                }
                Spacer()
                Text(kind.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Text((entry?.date ?? .now).formatted(.dateTime.day().month(.abbreviated)))
                    .font(Theme.Typeface.captionBold)
                    .foregroundStyle(kind.ink)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, Theme.Spacing.xxs)
                    .background(kind.tint, in: .capsule)
            }
            if prompts.indices.contains(index) && answers.indices.contains(index) {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    Text(prompts[index])
                        .font(Theme.Typeface.statement)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    TextField("Write freely…", text: $answers[index], axis: .vertical)
                        .font(Theme.Typeface.body)
                        .lineLimit(6...)
                        .focused($focused)
                }
                .id(index)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
            Spacer()
            HStack {
                CircleIconButton(symbol: "chevron.left", label: "Previous prompt") { move(-1) }
                    .disabled(index == 0)
                    .opacity(index == 0 ? Theme.Opacity.disabled : 1)
                Spacer()
                Text("\(index + 1) of \(prompts.count)")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.secondary)
                    .monospacedDigit()
                Spacer()
                if index + 1 < prompts.count {
                    CircleIconButton(symbol: "chevron.right", label: "Next prompt") { move(1) }
                } else {
                    Button("Save", action: save)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.onAccent)
                        .padding(.horizontal, Theme.Spacing.lg)
                        .frame(minHeight: Theme.Size.tapTarget)
                        .background(Theme.accent, in: .capsule)
                        .buttonStyle(PressStyle())
                        .disabled(!hasWords)
                        .opacity(hasWords ? 1 : Theme.Opacity.disabled)
                }
            }
        }
        .padding(Theme.Spacing.gutter)
        .background(kind.tint.opacity(0.35).ignoresSafeArea())
        .paperBackground()
        .animation(Motion.respecting(reduceMotion, Motion.step), value: index)
        .sensoryFeedback(.selection, trigger: index)
        .confirmationDialog("Are you sure?", isPresented: $confirmsQuit, titleVisibility: .visible) {
            Button("Quit", role: .destructive) { dismiss() }
            Button("Go Back", role: .cancel) {}
        } message: {
            Text("If you quit, your progress will be lost.")
        }
        .onAppear {
            answers = entry?.answers ?? []
            while answers.count < prompts.count { answers.append("") }
            focused = true
        }
    }

    private var hasWords: Bool {
        answers.contains { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    private func move(_ step: Int) {
        index = min(max(index + step, 0), kind.prompts.count - 1)
    }

    private func save() {
        let clean = answers.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        if let entry {
            entry.answers = clean
            toasts.show("Changes Saved")
        } else {
            context.insert(JournalEntry(date: .now, kind: kind, answers: clean))
            toasts.show("Entry saved")
            model.recordActivity()
        }
        dismiss()
    }
}
