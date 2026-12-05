import SwiftData
import SwiftUI

/// The "..." on a book: Edit, then Finish and Abandon for a book in progress, or Restart for one
/// that was finished or put down, and Delete. Deleting asks first.
struct BookMenu: View {
    let book: Book
    /// When set, the menu only asks: the caller closes its screen and deletes the book itself.
    var onDelete: (() -> Void)?
    /// A plain toolbar icon instead of the square button.
    var isCompact = false
    @Environment(AppModel.self) private var model
    @Environment(LibraryRouter.self) private var router
    @Environment(\.modelContext) private var context
    @State private var confirmsAbandon = false
    @State private var confirmsDelete = false
    @State private var changes = 0
    @State private var removals = 0

    var body: some View {
        Menu {
            Button("Edit", systemImage: "pencil") { router.sheet = .edit(book) }
            switch book.status {
            case .reading, .toRead:
                Button("Finish", systemImage: "checkmark.seal") { router.sheet = .finish(book) }
                if book.status == .reading {
                    Button("Abandon", systemImage: "xmark.circle") { confirmsAbandon = true }
                }
            case .finished, .abandoned:
                Button("Restart", systemImage: "arrow.counterclockwise") {
                    SessionActions.restart(book)
                    changes += 1
                }
            }
            Divider()
            Button("Delete Book", systemImage: "trash", role: .destructive) { confirmsDelete = true }
        } label: {
            if isCompact {
                Image(systemName: "ellipsis.circle")
            } else {
                Image(systemName: "ellipsis")
                    .font(.body.weight(.bold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.primaryButton, height: Theme.Size.primaryButton)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.Radius.control)
                            .strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.hairline)
                    }
                    .contentShape(.rect)
            }
        }
        .accessibilityLabel("Book options")
        .alert("Abandon book?", isPresented: $confirmsAbandon) {
            Button("Cancel", role: .cancel) {}
            Button("Abandon Book", role: .destructive) {
                SessionActions.abandon(book)
                changes += 1
            }
        } message: {
            Text("Your reading sessions from this book still count in your statistics, but the book will not be counted. You can restart it from the options menu.")
        }
        .alert("Delete \(book.title)?", isPresented: $confirmsDelete) {
            Button("Cancel", role: .cancel) {}
            Button("Delete Book", role: .destructive) {
                removals += 1
                if let onDelete {
                    onDelete()
                } else {
                    SessionActions.delete(book, context: context, model: model)
                }
            }
        } message: {
            Text("Deletes the book with its sessions, notes and cover photo. This cannot be undone.")
        }
        .sensoryFeedback(.impact(weight: .light), trigger: changes)
        .sensoryFeedback(.warning, trigger: removals)
    }
}
