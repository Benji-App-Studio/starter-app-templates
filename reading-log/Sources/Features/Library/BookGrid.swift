import SwiftUI

/// Books as covers in three columns, each with its title, author and a thin progress line.
struct BookGrid: View {
    let books: [Book]
    @Environment(LibraryRouter.self) private var router

    private let columns = [GridItem(.adaptive(minimum: Theme.Size.gridCoverWidth), spacing: Theme.Spacing.md, alignment: .top)]

    var body: some View {
        LazyVGrid(columns: columns, spacing: Theme.Spacing.lg) {
            ForEach(books) { book in
                Button {
                    router.path.append(book)
                } label: {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        BookCover(book: book, width: Theme.Size.gridCoverWidth)
                        Text(book.title)
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.ink)
                            .lineLimit(2)
                        Text("by \(book.author)")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                            .lineLimit(1)
                        if book.status == .finished {
                            StarRating(rating: book.rating, size: .caption2)
                        } else if book.status != .toRead {
                            Text(book.progressText)
                                .font(Theme.Typeface.badge)
                                .monospacedDigit()
                                .foregroundStyle(Theme.accent)
                        }
                    }
                    .multilineTextAlignment(.leading)
                    .frame(width: Theme.Size.gridCoverWidth, alignment: .leading)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
            }
        }
    }
}
