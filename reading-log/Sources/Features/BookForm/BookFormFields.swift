import SwiftData
import SwiftUI

/// The fields of the book form, in the reference's order: cover and format, title, author, pages,
/// shelves, genre, progress unit, then the two status boxes with what each one needs.
struct BookFormFields: View {
    @Binding var draft: BookDraft
    @Query(sort: \Shelf.createdAt) private var shelves: [Shelf]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .top, spacing: Theme.Spacing.lg) {
                CoverPicker(draft: $draft)
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(BookFormat.allCases) { format in
                        CheckRow(title: format.title, isOn: draft.format == format) { draft.format = format }
                    }
                }
            }
            .padding(.bottom, Theme.Spacing.xs)

            FormField(title: "Book title*", text: $draft.title)
            FormField(title: "Book author*", text: $draft.author)
            FormField(title: "Number of pages*", text: $draft.pages, keyboard: .numberPad)

            if !shelves.isEmpty {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    SectionLabel(title: "Shelves")
                    ScrollView(.horizontal) {
                        HStack(spacing: Theme.Spacing.xs) {
                            ForEach(shelves) { shelf in
                                Chip(title: shelf.name, isSelected: draft.shelves.contains(shelf.name)) {
                                    if draft.shelves.contains(shelf.name) {
                                        draft.shelves.remove(shelf.name)
                                    } else {
                                        draft.shelves.insert(shelf.name)
                                    }
                                }
                            }
                        }
                    }
                    .scrollIndicators(.hidden)
                }
            }

            Menu {
                Picker("Genre", selection: $draft.genre) {
                    Text("No genre").tag("")
                    ForEach(LibraryConfig.genres, id: \.self) { Text($0).tag($0) }
                }
            } label: {
                HStack {
                    Text(draft.genre.isEmpty ? "Genre" : draft.genre)
                        .foregroundStyle(draft.genre.isEmpty ? Theme.muted : Theme.ink)
                    Spacer()
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.footnote)
                        .foregroundStyle(Theme.muted)
                }
                .font(Theme.Typeface.body)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.primaryButton - Theme.Spacing.xs)
                .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.control))
                .contentShape(.rect)
            }
            .accessibilityLabel("Genre")
            .accessibilityValue(draft.genre.isEmpty ? "None" : draft.genre)

            VStack(alignment: .leading, spacing: 0) {
                SectionLabel(title: "Progress in")
                    .padding(.bottom, Theme.Spacing.xxs)
                HStack(spacing: Theme.Spacing.lg) {
                    CheckRow(title: "Pages", isOn: !draft.usesPercent) { draft.usesPercent = false }
                    CheckRow(title: "Percentages", isOn: draft.usesPercent) { draft.usesPercent = true }
                }
            }

            VStack(alignment: .leading, spacing: 0) {
                CheckRow(title: "Book I've read in the past", isOn: draft.status == .past, isSquare: true) {
                    draft.status = draft.status == .past ? .toRead : .past
                }
                CheckRow(title: "Book I'm currently reading", isOn: draft.status == .reading, isSquare: true) {
                    draft.status = draft.status == .reading ? .toRead : .reading
                }
            }

            Group {
                switch draft.status {
                case .past:
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        VStack(alignment: .leading, spacing: 0) {
                            Text("Rate this book")
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.muted)
                            StarRating(rating: draft.rating, size: .title2) { draft.rating = $0 }
                        }
                        DatePicker("Finish date", selection: $draft.finishDate, in: ...Date.now, displayedComponents: .date)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.ink)
                            .frame(minHeight: Theme.Size.tapTarget)
                    }
                    .transition(.opacity)
                case .reading:
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        FormField(title: "Type current page", text: $draft.currentPage, keyboard: .numberPad, problem: draft.pageProblem)
                        DatePicker("Start date", selection: $draft.startDate, in: ...Date.now, displayedComponents: .date)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.ink)
                            .frame(minHeight: Theme.Size.tapTarget)
                    }
                    .transition(.opacity)
                case .toRead:
                    EmptyView()
                }
            }
            .animation(Motion.quick, value: draft.status)
        }
        .sensoryFeedback(.selection, trigger: draft.status)
        .sensoryFeedback(.selection, trigger: draft.format)
        .sensoryFeedback(.selection, trigger: draft.rating)
    }
}
