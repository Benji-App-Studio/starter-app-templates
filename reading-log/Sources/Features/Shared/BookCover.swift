import SwiftUI

/// A book's cover at a given width: the reader's photo, a bundled sample cover, or a cloth cover
/// drawn from the title when there is neither.
struct BookCover: View {
    let title: String
    let author: String
    var coverFile: String?
    var sampleCover: String?
    var width: CGFloat = Theme.Size.gridCoverWidth

    init(book: Book, width: CGFloat = Theme.Size.gridCoverWidth) {
        title = book.title
        author = book.author
        coverFile = book.coverFile
        sampleCover = book.sampleCover
        self.width = width
    }

    init(title: String, author: String, coverFile: String? = nil, sampleCover: String? = nil, width: CGFloat = Theme.Size.gridCoverWidth) {
        self.title = title
        self.author = author
        self.coverFile = coverFile
        self.sampleCover = sampleCover
        self.width = width
    }

    private var height: CGFloat { width / Theme.coverRatio }
    private var radius: CGFloat { max(Theme.Radius.cover * width / Theme.Size.gridCoverWidth, 4) }

    var body: some View {
        Group {
            if let coverFile, let image = CoverStore.image(named: coverFile) {
                Image(uiImage: image).resizable().scaledToFill()
            } else if let sampleCover {
                Image(sampleCover).resizable().scaledToFill()
            } else {
                ClothCover(title: title, author: author, width: width)
            }
        }
        .frame(width: width, height: height)
        .clipShape(.rect(cornerRadius: radius))
        .overlay {
            RoundedRectangle(cornerRadius: radius)
                .strokeBorder(Theme.ink.opacity(0.08), lineWidth: Theme.Stroke.hairline)
        }
        .accessibilityElement()
        .accessibilityLabel("Cover of \(title.isEmpty ? "untitled book" : title)")
    }
}
