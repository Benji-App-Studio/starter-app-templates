import SwiftData
import SwiftUI

/// "What are you reading?" The reference shows a grid from a book database here; this app has no
/// database, so the first book is added by hand: cover photo, title, author, pages and whether it
/// is being read now. Once added, the step shows the book instead of the form.
struct FirstBookStep: View {
    let step: OnboardingStep
    @Binding var added: Book?
    let onNext: () -> Void
    @Environment(\.modelContext) private var context
    @State private var draft = BookDraft()
    @State private var saves = 0

    var body: some View {
        StepScaffold(spacing: Theme.Spacing.lg) {
            QuestionBubble(text: step.text)
            if let added {
                VStack(spacing: Theme.Spacing.md) {
                    BookCover(book: added, width: Theme.Size.heroCoverWidth * 0.7)
                    VStack(spacing: Theme.Spacing.xxs) {
                        Text(added.title)
                            .font(Theme.Typeface.title3)
                            .foregroundStyle(Theme.ink)
                        Text("by \(added.author)")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                    }
                    .multilineTextAlignment(.center)
                    Label("On your shelf", systemImage: "checkmark.circle.fill")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.forest)
                }
                .frame(maxWidth: .infinity)
                .card(padding: Theme.Spacing.xl)
                .transition(.opacity)
            } else {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    HStack(alignment: .top, spacing: Theme.Spacing.lg) {
                        CoverPicker(draft: $draft)
                        VStack(spacing: Theme.Spacing.sm) {
                            FormField(title: "Book title*", text: $draft.title)
                            FormField(title: "Book author*", text: $draft.author)
                            FormField(title: "Number of pages*", text: $draft.pages, keyboard: .numberPad)
                        }
                    }
                    CheckRow(title: "I'm reading it now", isOn: draft.status == .reading, isSquare: true) {
                        draft.status = draft.status == .reading ? .toRead : .reading
                    }
                    if draft.status == .reading {
                        FormField(title: "Type current page", text: $draft.currentPage, keyboard: .numberPad, problem: draft.pageProblem)
                            .transition(.opacity)
                    }
                }
                .card()
                .animation(Motion.quick, value: draft.status)
                .transition(.opacity)
            }
        } footer: {
            PrimaryButton(title: added == nil ? "Add book" : "Continue", isEnabled: added != nil || draft.isValid, action: save)
        }
        .animation(Motion.screen, value: added == nil)
        .sensoryFeedback(.success, trigger: saves)
        .sensoryFeedback(.selection, trigger: draft.status)
    }

    private func save() {
        if added != nil {
            onNext()
            return
        }
        guard draft.isValid else { return }
        Keyboard.dismiss()
        let book = draft.makeBook()
        context.insert(book)
        added = book
        saves += 1
    }
}
