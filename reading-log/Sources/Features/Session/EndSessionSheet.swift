import SwiftUI

/// "End reading session": the page the reader got to, then Save, or throw the session away.
struct EndSessionSheet: View {
    let book: Book
    let startPage: Int
    let onSave: (Int) -> Void
    let onDiscard: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @FocusState private var isTyping: Bool

    private var page: Int? { Int(text) }

    private var problem: String? {
        guard let page else { return nil }
        if page > book.pageCount { return "This book has \(book.pageCount) pages." }
        if page < startPage { return "You started this session on page \(startPage)." }
        return nil
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            SheetHeader(title: "End reading session", symbol: "book.closed.fill") { dismiss() }
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("Please enter the page you got to.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
                FormField(title: "Page", text: $text, keyboard: .numberPad, problem: problem)
                    .focused($isTyping)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            Spacer(minLength: 0)
            VStack(spacing: Theme.Spacing.xs) {
                PrimaryButton(title: "Save", isEnabled: page != nil && problem == nil) {
                    guard let page else { return }
                    dismiss()
                    onSave(page)
                }
                LinkButton(title: "Don't save session", ink: Theme.danger) {
                    dismiss()
                    onDiscard()
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xs)
        }
        .background(Theme.surface.ignoresSafeArea())
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .dynamicTypeSize(...Theme.typeLimit)
        .onAppear {
            text = String(startPage)
            isTyping = true
        }
    }
}
