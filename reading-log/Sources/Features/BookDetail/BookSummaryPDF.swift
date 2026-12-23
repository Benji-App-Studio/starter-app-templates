import UIKit

/// Builds the PRO "book summary": one PDF with the book's numbers, quotes, thoughts, words and
/// characters, made on the phone and written to the temporary folder for sharing.
enum BookSummaryPDF {
    private static let page = CGRect(x: 0, y: 0, width: 612, height: 792)
    private static let margin: CGFloat = 54

    static func make(for book: Book) -> URL? {
        let text = NSMutableAttributedString()
        func add(_ string: String, size: CGFloat, weight: UIFont.Weight = .regular, serif: Bool = false, space: CGFloat = 8) {
            let base = UIFont.systemFont(ofSize: size, weight: weight)
            let font = serif ? base.fontDescriptor.withDesign(.serif).map { UIFont(descriptor: $0, size: size) } ?? base : base
            let style = NSMutableParagraphStyle()
            style.paragraphSpacing = space
            text.append(NSAttributedString(string: string + "\n", attributes: [
                .font: font, .paragraphStyle: style,
            ]))
        }

        add(book.title, size: 26, weight: .bold, serif: true, space: 2)
        add("by \(book.author)", size: 14, space: 14)
        add("Pages read: \(book.currentPage) of \(book.pageCount)", size: 12, space: 2)
        add("Reading time: \(ReadingFormat.full(book.totalSeconds))", size: 12, space: 2)
        add("Sessions: \(book.sessions.count)", size: 12, space: 2)
        if book.rating > 0 { add("Rating: \(book.rating.formatted()) of 5", size: 12, space: 2) }
        if let finished = book.finishedAt { add("Finished: \(finished.formatted(date: .long, time: .omitted))", size: 12, space: 2) }

        for kind in NoteKind.allCases {
            let notes = book.notes(of: kind).reversed()
            guard !notes.isEmpty else { continue }
            add("\n\(kind.plural)", size: 17, weight: .semibold, serif: true)
            for note in notes {
                let pageMark = note.page.map { " (p. \($0))" } ?? ""
                switch kind {
                case .quote: add("“\(note.text)”\(pageMark)", size: 12, serif: true)
                case .thought: add("\(note.text)\(pageMark)", size: 12)
                case .word: add("\(note.text): \(note.detail)", size: 12)
                }
            }
        }
        if !book.characters.isEmpty {
            add("\nCharacters", size: 17, weight: .semibold, serif: true)
            for person in book.characters.sorted(by: { $0.createdAt < $1.createdAt }) {
                let about = person.about.isEmpty ? "" : ": \(person.about)"
                add("\(person.name) (\(person.role.title.lowercased()))\(about)", size: 12)
            }
        }
        add("\nMade with \(AppConfig.name)", size: 10)

        let storage = NSTextStorage(attributedString: text)
        let layout = NSLayoutManager()
        storage.addLayoutManager(layout)
        let renderer = UIGraphicsPDFRenderer(bounds: page)
        let data = renderer.pdfData { context in
            var drawn = 0
            repeat {
                let container = NSTextContainer(size: CGSize(width: page.width - margin * 2, height: page.height - margin * 2))
                layout.addTextContainer(container)
                context.beginPage()
                let range = layout.glyphRange(for: container)
                layout.drawGlyphs(forGlyphRange: range, at: CGPoint(x: margin, y: margin))
                drawn = NSMaxRange(range)
                if range.length == 0 { break }
            } while drawn < layout.numberOfGlyphs
        }
        let safeName = book.title.components(separatedBy: CharacterSet.alphanumerics.union(.whitespaces).inverted).joined()
        let url = FileManager.default.temporaryDirectory.appending(path: "\(safeName.isEmpty ? "Book" : safeName) summary.pdf")
        do {
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }
}
