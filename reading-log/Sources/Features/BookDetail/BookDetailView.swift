import SwiftData
import SwiftUI

/// A book's own page: where it stands, the pace, its sessions, an end date to aim for, a chart of
/// the last days, the notes kept for it, a PDF summary (PRO), a card to share and who it is lent to.
struct BookDetailView: View {
    let book: Book
    @Environment(AppModel.self) private var model
    @Environment(LibraryRouter.self) private var router
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    /// Set when Delete was confirmed; the book is removed once this page has closed.
    @State private var isDeleting = false
    @Query private var books: [Book]
    @State private var showsInfographic = false
    @State private var showsLend = false
    @State private var lendName = ""
    @State private var summaryURL: URL?

    private var sessions: [ReadingSession] { book.liveSessions.sorted { $0.date > $1.date } }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                header
                actionRow
                HStack(spacing: Theme.Spacing.sm) {
                    StatTile(symbol: "book.pages", label: "Pages read", value: "\(book.currentPage)/\(book.pageCount)")
                    StatTile(symbol: "clock", label: "Read time", value: ReadingFormat.full(book.totalSeconds))
                }
                if let left = book.secondsToFinish {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text("Reading the same you will finish the book in")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                        Text(ReadingFormat.full(left))
                            .font(Theme.Typeface.stat)
                            .monospacedDigit()
                            .foregroundStyle(Theme.ink)
                    }
                    .card()
                }
                sessionsCard
                goalCard
                if book.status == .finished {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        SectionLabel(title: "Your rating")
                        StarRating(rating: book.rating, size: .title2) { book.rating = $0 }
                    }
                    .card()
                }
                BookProgressChart(sessions: sessions)
                notesCard
                summaryCard
                shareCard
                lendCard
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollIndicators(.hidden)
        .background(alignment: .top) { CoverGlow(book: book) }
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle(book.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                BookMenu(book: book, onDelete: {
                    isDeleting = true
                    dismiss()
                }, isCompact: true)
            }
        }
        .sheet(isPresented: $showsInfographic) { InfographicSheet(book: book) }
        .onDisappear {
            if isDeleting { SessionActions.delete(book, context: context, model: model) }
        }
        .alert("Lend the book", isPresented: $showsLend) {
            TextField("Name", text: $lendName)
            Button("Lend") {
                let name = lendName.trimmingCharacters(in: .whitespaces)
                book.lentTo = name.isEmpty ? nil : name
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Enter the name to whom you are lending the book!")
        }
        .sensoryFeedback(.selection, trigger: book.rating)
        .sensoryFeedback(.impact(weight: .light), trigger: book.lentTo)
    }

    private var header: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            BookCover(book: book, width: Theme.Size.gridCoverWidth)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                BookStatusLabel(status: book.status)
                Text(book.title)
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(Theme.ink)
                Text(book.author)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                if !book.genre.isEmpty {
                    Text(book.genre)
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.muted)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .padding(.vertical, Theme.Spacing.xxs)
                        .background(Theme.well, in: .capsule)
                }
                Label(book.format.title, systemImage: book.format.symbol)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            Spacer(minLength: 0)
        }
        .padding(.top, Theme.Spacing.sm)
    }

    @ViewBuilder private var actionRow: some View {
        if book.status != .finished {
            HStack(spacing: Theme.Spacing.xs) {
                PrimaryButton(
                    title: book.status == .reading ? "Continue Reading" : "Start Reading", systemImage: "play.fill"
                ) { router.read(book, model: model, books: books) }
                SecondaryButton(title: "Log", systemImage: "plus") { router.sheet = .manualSession(book) }
                    .frame(width: Theme.Size.smallArt)
            }
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
    }

    private var sessionsCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Button {
                router.path.append(LibraryRoute.sessions(book))
            } label: {
                HStack {
                    Text("Reading Sessions (\(sessions.count))")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(Theme.muted)
                }
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            if sessions.isEmpty {
                Text("No sessions yet. Start reading and stop the timer to log your first one.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
            } else {
                ForEach(sessions.prefix(3)) { session in
                    HStack {
                        Text(session.date.formatted(date: .abbreviated, time: .omitted))
                            .foregroundStyle(Theme.ink)
                        Spacer()
                        Text("\(session.pages) pages")
                            .foregroundStyle(Theme.muted)
                        Text(ReadingFormat.full(session.seconds))
                            .foregroundStyle(Theme.muted)
                            .monospacedDigit()
                    }
                    .font(Theme.Typeface.callout)
                }
            }
        }
        .card()
    }

    private var goalCard: some View {
        Button {
            router.sheet = .endGoal(book)
        } label: {
            HStack(spacing: Theme.Spacing.md) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    SectionLabel(title: "End date goal")
                    Text(book.endGoal.map { $0.formatted(date: .abbreviated, time: .omitted) } ?? "Not set")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    SectionLabel(title: "Read time / day")
                    Text(dailyNeed)
                        .font(Theme.Typeface.headline)
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "pencil")
                    .foregroundStyle(Theme.accent)
            }
            .card()
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
        .accessibilityHint("Sets the date to finish this book by")
    }

    /// The reading time a day needed to finish by the end date, at this book's pace.
    private var dailyNeed: String {
        guard let goal = book.endGoal, let left = book.secondsToFinish else { return "0h 0m" }
        let days = max(Calendar.current.dateComponents([.day], from: .now, to: goal).day ?? 0, 0) + 1
        return ReadingFormat.hoursMinutes(left / days)
    }

    private var notesCard: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(NoteKind.allCases) { kind in
                counter(kind.plural, symbol: kind.symbol, count: book.notes(of: kind).count) {
                    router.path.append(LibraryRoute.notes(book, kind))
                }
            }
            counter("Characters", symbol: "person.2", count: book.characters.count) {
                router.path.append(LibraryRoute.characters(book))
            }
        }
    }

    private func counter(_ title: String, symbol: String, count: Int, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xxs) {
                Image(systemName: symbol)
                    .font(.body)
                    .foregroundStyle(Theme.accent)
                    .frame(height: Theme.Size.icon)
                Text("\(count)")
                    .font(Theme.Typeface.stat)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                Text(title)
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(Theme.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.Spacing.sm)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("\(count) \(title)")
    }

    /// A card's spot illustration beside its one-line explanation.
    private func artLine(_ art: Artwork, _ text: String) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(art: art)
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.cardArt, height: Theme.Size.cardArt)
                .accessibilityHidden(true)
            Text(text)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            artLine(.featureSummary, "Generate a PDF summary of all the data you added for this book.")
            if let summaryURL {
                ShareLink(item: summaryURL) {
                    Label("Share summary", systemImage: "square.and.arrow.up")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.onAccent)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: Theme.Size.tapTarget)
                        .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.control))
                }
                .buttonStyle(PrimaryPressStyle())
                .transition(.opacity)
            } else {
                Button {
                    if model.entitled {
                        withAnimation(Motion.quick) { summaryURL = BookSummaryPDF.make(for: book) }
                    } else {
                        model.lockedTap()
                    }
                } label: {
                    Label(model.entitled ? "Generate Summary" : "Generate Summary (PRO)",
                          systemImage: model.entitled ? "doc.richtext" : "lock.fill")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: Theme.Size.tapTarget)
                        .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.control))
                        .contentShape(.rect(cornerRadius: Theme.Radius.control))
                }
                .buttonStyle(PressStyle())
            }
        }
        .card()
        .sensoryFeedback(.success, trigger: summaryURL) { _, new in new != nil }
    }

    private var shareCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            artLine(.featureStats, "This infographic shows your reading stats for this book, in three looks to share.")
            Button {
                showsInfographic = true
            } label: {
                Label("See Infographic", systemImage: "chart.bar.doc.horizontal")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: Theme.Size.tapTarget)
                    .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.control))
                    .contentShape(.rect(cornerRadius: Theme.Radius.control))
            }
            .buttonStyle(PressStyle())
        }
        .card()
    }

    private var lendCard: some View {
        Button {
            if book.lentTo == nil {
                lendName = ""
                showsLend = true
            } else {
                book.lentTo = nil
            }
        } label: {
            HStack {
                Label(book.lentTo.map { "Book lent to \($0)" } ?? "Book not lent", systemImage: "arrow.left.arrow.right")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Text(book.lentTo == nil ? "Lend" : "Returned")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.accent)
            }
            .frame(minHeight: Theme.Size.tapTarget)
            .card()
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
    }
}
