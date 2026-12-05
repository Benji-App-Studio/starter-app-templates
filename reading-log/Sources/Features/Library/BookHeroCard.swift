import SwiftData
import SwiftUI

/// One book, large, as the library's page: the cover over a soft blur of itself, the dates and
/// progress, and the action that fits its status (Continue Reading, Start Reading, Share).
struct BookHeroCard: View {
    let book: Book
    @Environment(AppModel.self) private var model
    @Environment(LibraryRouter.self) private var router
    @Query private var books: [Book]

    @Environment(\.dynamicTypeSize) private var typeSize

    /// Height everything under the cover needs (dates, title, status, stars, progress, buttons).
    private var detailsHeight: CGFloat {
        typeSize.isAccessibilitySize ? 460 : typeSize > .large ? 380 : 330
    }

    var body: some View {
        GeometryReader { proxy in
            card(coverWidth: min(
                Theme.Size.heroCoverWidth,
                max((proxy.size.height - detailsHeight) * Theme.coverRatio, Theme.Size.gridCoverWidth)
            ))
        }
    }

    private func card(coverWidth: CGFloat) -> some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.sm) {
                Button {
                    router.path.append(book)
                } label: {
                    BookCover(book: book, width: coverWidth)
                        .shadow(color: .black.opacity(0.18), radius: 16, y: 10)
                }
                .buttonStyle(PressStyle())
                .accessibilityHint("Opens the book's page")
                .padding(.top, Theme.Spacing.sm)

                VStack(spacing: Theme.Spacing.xxs) {
                    if let dateLine {
                        Text(dateLine)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }
                    Text(book.title)
                        .font(Theme.Typeface.title2)
                        .foregroundStyle(Theme.ink)
                    Text("by \(book.author)")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                }
                .multilineTextAlignment(.center)

                HStack(spacing: Theme.Spacing.md) {
                    if !book.genre.isEmpty {
                        Label(book.genre, systemImage: "tag")
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.muted)
                    }
                    BookStatusLabel(status: book.status)
                }

                if book.status == .finished {
                    StarRating(rating: book.rating)
                }

                VStack(spacing: Theme.Spacing.xs) {
                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Theme.track)
                            Capsule().fill(book.status == .finished ? Theme.forest : Theme.accent)
                                .frame(width: max(Theme.Size.progressBar, proxy.size.width * book.progress))
                        }
                    }
                    .frame(height: Theme.Size.progressBar)
                    .animation(Motion.value, value: book.progress)
                    Text(book.progressText)
                        .font(Theme.Typeface.headline)
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText())
                }
                .padding(.horizontal, Theme.Spacing.section)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Progress \(book.progressText)")

                actions
                    .padding(.top, Theme.Spacing.xs)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.md)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .background(alignment: .top) { CoverGlow(book: book) }
    }

    private var dateLine: String? {
        switch book.status {
        case .finished: book.finishedAt.map { "Finished \($0.formatted(date: .long, time: .omitted))" }
        case .reading, .abandoned: book.startedAt.map { "Started On \($0.formatted(date: .long, time: .omitted))" }
        case .toRead: "Added \(book.addedAt.formatted(date: .long, time: .omitted))"
        }
    }

    @ViewBuilder private var actions: some View {
        HStack(spacing: Theme.Spacing.xs) {
            switch book.status {
            case .reading:
                PrimaryButton(title: "Continue Reading", systemImage: "play.fill") {
                    router.read(book, model: model, books: books)
                }
                squareButton("plus", label: "Add a reading session by hand") { router.sheet = .manualSession(book) }
            case .toRead:
                PrimaryButton(title: "Start Reading", systemImage: "play.fill") {
                    router.read(book, model: model, books: books)
                }
            case .finished:
                ShareLink(item: "I've read \(book.title) by \(book.author). Tracked with \(AppConfig.name).") {
                    Label("Share", systemImage: "square.and.arrow.up")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.onAccent)
                        .frame(maxWidth: .infinity)
                        .frame(height: Theme.Size.primaryButton)
                        .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.control))
                }
                .buttonStyle(PrimaryPressStyle())
            case .abandoned:
                PrimaryButton(title: "Pick it up again", systemImage: "play.fill") {
                    router.read(book, model: model, books: books)
                }
            }
            BookMenu(book: book)
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }

    private func squareButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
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
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}
