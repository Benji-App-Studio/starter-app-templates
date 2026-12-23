import SwiftUI

/// A reading session as a row: the book, the pages and the time.
struct SessionRow: View {
    let session: ReadingSession

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            if let book = session.book {
                BookCover(book: book, width: Theme.Size.thumbCoverWidth)
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(session.book?.title ?? "Deleted book")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
                Text(session.book?.author ?? "")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .lineLimit(1)
            }
            Spacer(minLength: Theme.Spacing.xs)
            VStack(alignment: .trailing, spacing: Theme.Spacing.xxs) {
                Text("\(session.pages) pages")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                Text(ReadingFormat.full(session.seconds))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .monospacedDigit()
        }
        .accessibilityElement(children: .combine)
    }
}
