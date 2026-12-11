import SwiftData
import SwiftUI

/// Add a book by hand, or edit one. The reference also offers an online search and an ISBN scan
/// here; this app has no book database, so the form is the whole screen.
struct BookFormSheet: View {
    /// The book being edited; nil adds a new one.
    var book: Book?
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var draft = BookDraft()
    @State private var loaded = false
    @State private var saves = 0

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: book == nil ? "Add book" : "Edit book") { dismiss() }
            ScrollView {
                BookFormFields(draft: $draft)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.md)
                    .padding(.bottom, Theme.Spacing.xl)
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollIndicators(.hidden)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: Theme.Spacing.xs) {
                if let problem = draft.pageProblem {
                    Label(problem, systemImage: "exclamationmark.circle")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.danger)
                        .transition(.opacity)
                }
                PrimaryButton(title: book == nil ? "Add Book" : "Save", isEnabled: draft.isValid, action: save)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(maxWidth: .infinity)
            .background(Theme.surface)
            .dynamicTypeSize(...Theme.denseTypeLimit)
            .animation(Motion.quick, value: draft.pageProblem)
        }
        .background(Theme.surface.ignoresSafeArea())
        .presentationDragIndicator(.visible)
        .dynamicTypeSize(...Theme.typeLimit)
        .sensoryFeedback(.success, trigger: saves)
        .onAppear {
            guard !loaded else { return }
            loaded = true
            if let book { draft = BookDraft(book: book) }
        }
    }

    private func save() {
        guard draft.isValid else { return }
        if let book {
            draft.write(to: book)
        } else {
            context.insert(draft.makeBook())
        }
        AchievementCheck.unlockEarned(
            books: SessionActions.allBooks(context), sessions: SessionActions.allSessions(context), model: model
        )
        saves += 1
        dismiss()
    }
}
