import SwiftUI

/// "Share infographic": a book's reading numbers as a card, in three looks the reader swipes
/// between, with a share button that sends the one showing.
struct InfographicSheet: View {
    let book: Book
    @Environment(\.dismiss) private var dismiss
    @Environment(\.palette) private var palette
    @Environment(\.displayScale) private var displayScale
    @State private var rendered: Image?
    @State private var page: InfographicStyle? = .paper

    private var style: InfographicStyle { page ?? .paper }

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

    private func card(_ style: InfographicStyle) -> InfographicCard {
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
            accent: Theme.accent.color(in: palette),
            style: style
        )
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: "Share infographic") { dismiss() }
            ScrollView {
                VStack(spacing: Theme.Spacing.sm) {
                    ScrollView(.horizontal) {
                        LazyHStack(alignment: .top, spacing: 0) {
                            ForEach(InfographicStyle.allCases) { style in
                                card(style)
                                    .shadow(color: .black.opacity(0.12), radius: 18, y: 8)
                                    .padding(.top, Theme.Spacing.lg)
                                    .padding(.bottom, Theme.Spacing.section)
                                    .containerRelativeFrame(.horizontal)
                                    .id(style)
                                    .accessibilityElement(children: .ignore)
                                    .accessibilityLabel("Infographic for \(book.title), \(style.title) style")
                            }
                        }
                        .scrollTargetLayout()
                    }
                    .scrollTargetBehavior(.paging)
                    .scrollPosition(id: $page)
                    .scrollIndicators(.hidden)

                    PageDots(count: InfographicStyle.allCases.count,
                             index: InfographicStyle.allCases.firstIndex(of: style) ?? 0,
                             noun: "Style")
                    Text(style.title)
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.muted)
                        .contentTransition(.opacity)
                        .animation(Motion.quick, value: style)
                        .accessibilityHidden(true)
                }
                .padding(.bottom, Theme.Spacing.lg)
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
        .sensoryFeedback(.selection, trigger: page)
        .task(id: style) {
            let renderer = ImageRenderer(content: card(style))
            renderer.scale = displayScale
            if let image = renderer.uiImage { rendered = Image(uiImage: image) }
        }
    }
}
