import SwiftData
import SwiftUI

/// Add a quote, a thought or a new word to a book. Typed by hand; nothing is recognised from
/// photos or speech.
struct NoteSheet: View {
    let book: Book
    let kind: NoteKind
    var page: Int?
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @State private var detail = ""
    @State private var pageText = ""
    @State private var saves = 0
    @FocusState private var isTyping: Bool

    private var isValid: Bool { !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            SheetHeader(title: "Add \(kind.title.lowercased())") { dismiss() }
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    if kind == .word {
                        FormField(title: kind.placeholder, text: $text, capitalization: .never)
                            .focused($isTyping)
                        area("Your definition…", text: $detail)
                    } else {
                        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                            SectionLabel(title: "Page")
                            FormField(title: "Page number", text: $pageText, keyboard: .numberPad)
                        }
                        area(kind.placeholder, text: $text)
                            .focused($isTyping)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryButton(title: "Save", isEnabled: isValid, action: save)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.surface)
        }
        .background(Theme.surface.ignoresSafeArea())
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .dynamicTypeSize(...Theme.typeLimit)
        .sensoryFeedback(.success, trigger: saves)
        .onAppear {
            if let page { pageText = String(page) }
            isTyping = true
        }
    }

    private func area(_ placeholder: String, text: Binding<String>) -> some View {
        TextField(placeholder, text: text, axis: .vertical)
            .lineLimit(4...10)
            .font(Theme.Typeface.body)
            .foregroundStyle(Theme.ink)
            .padding(Theme.Spacing.md)
            .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.control))
    }

    private func save() {
        guard isValid else { return }
        let note = BookNote(
            book: nil, kind: kind,
            text: text.trimmingCharacters(in: .whitespacesAndNewlines),
            detail: detail.trimmingCharacters(in: .whitespacesAndNewlines),
            page: kind == .word ? nil : Int(pageText)
        )
        context.insert(note)
        // Adding through the book's own list makes every screen showing the book update at once.
        book.notes.append(note)
        AchievementCheck.unlockEarned(
            books: SessionActions.allBooks(context), sessions: SessionActions.allSessions(context), model: model
        )
        saves += 1
        dismiss()
    }
}
