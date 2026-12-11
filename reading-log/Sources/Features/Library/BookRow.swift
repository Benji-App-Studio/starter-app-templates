import SwiftUI

/// A book as a list row: cover, title, author, a status line and how far along it is.
struct BookRow: View {
    let book: Book

    private var statusLine: String {
        switch book.status {
        case .finished: book.finishedAt.map { "Finished \($0.formatted(date: .abbreviated, time: .omitted))" } ?? "Finished"
        case .reading: book.startedAt.map { "Started On \($0.formatted(date: .abbreviated, time: .omitted))" } ?? "Reading"
        case .abandoned: "Did Not Finish"
        case .toRead: "To Read"
        }
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            BookCover(book: book, width: Theme.Size.rowCoverWidth)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(book.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
                Text(book.author)
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(Theme.muted)
                    .lineLimit(1)
                Text(statusLine)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                if book.status == .finished {
                    StarRating(rating: book.rating, size: .caption)
                } else if book.status != .toRead {
                    Text("\(book.progress.formatted(.percent.precision(.fractionLength(0)))) completed")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.accent)
                }
            }
            .multilineTextAlignment(.leading)
            Spacer(minLength: Theme.Spacing.xs)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.bold))
                .foregroundStyle(Theme.muted)
        }
        .padding(Theme.Spacing.sm)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
        .contentShape(.rect(cornerRadius: Theme.Radius.row))
    }
}
