import SwiftUI

/// "Share infographic": a book's reading numbers as a card, with a share button.
struct InfographicSheet: View {
    let book: Book
    @Environment(\.dismiss) private var dismiss
    @Environment(\.palette) private var palette
    @Environment(\.displayScale) private var displayScale
    @State private var rendered: Image?

    private var stats: ReadingStats { ReadingStats(sessions: book.liveSessions) }

    private var coverImage: Image? {
        if let file = book.coverFile, let image = CoverStore.image(named: file) { return Image(uiImage: image) }
        if let sample = book.sampleCover { return Image(sample) }
        return nil
    }

    private var dates: String {
        let start = book.startedAt?.formatted(date: .abbreviated, time: .omitted)
        let end = book.finishedAt?.formatted(date: .abbreviated, time: .omitted)
        switch (start, end) {
        case let (start?, end?): return "\(start) - \(end)"
        case let (start?, nil): return "Since \(start)"
        default: return "Not started yet"
        }
    }

    private var card: InfographicCard {
        InfographicCard(
            title: book.title, author: book.author, cover: coverImage,
            isFinished: book.status == .finished, rating: book.status == .finished ? book.rating : 0, dates: dates,
            stats: [
                (ReadingFormat.hoursMinutes(book.totalSeconds), "Total reading time"),
                ("\(book.totalPagesRead)", "Total pages read"),
                (ReadingFormat.decimal(book.pagesPerHour), "Reading speed (pages/h)"),
                ("\(stats.mostPagesInDay)", "Most pages / day"),
                ("\(stats.mostMinutesInDay)", "Most minutes / day"),
            ],
            accent: Theme.accent.color(in: palette)
        )
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: "Share infographic") { dismiss() }
            ScrollView {
                card
                    .shadow(color: .black.opacity(0.12), radius: 18, y: 8)
                    .padding(.vertical, Theme.Spacing.lg)
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Infographic for \(book.title)")
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Group {
                if let rendered {
                    ShareLink(item: rendered, preview: SharePreview(book.title, image: rendered)) {
                        Label("Share", systemImage: "square.and.arrow.up")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.onAccent)
                            .frame(maxWidth: .infinity)
                            .frame(height: Theme.Size.primaryButton)
                            .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.control))
                    }
                    .buttonStyle(PrimaryPressStyle())
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.sm)
            .background(Theme.background)
        }
        .background(Theme.background.ignoresSafeArea())
        .presentationDragIndicator(.visible)
        .dynamicTypeSize(...Theme.typeLimit)
        .task {
            let renderer = ImageRenderer(content: card)
            renderer.scale = displayScale
            if let image = renderer.uiImage { rendered = Image(uiImage: image) }
        }
    }
}
