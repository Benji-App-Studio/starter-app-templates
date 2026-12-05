import SwiftUI

/// The library's own top bar, in the reference's order: add, shelves, the wordmark, options,
/// search and Get Pro. Under it, the shelf being shown; tapping it changes the shelf.
struct LibraryTopBar: View {
    let bookCount: Int
    @Environment(AppModel.self) private var model
    @Environment(LibraryRouter.self) private var router

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            HStack(spacing: Theme.Spacing.xxs) {
                IconButton(systemImage: "plus", label: "Add a book") {
                    router.addBook(count: bookCount, model: model)
                }
                IconButton(systemImage: "books.vertical", label: "Shelves") { router.path.append(LibraryRoute.shelves) }
                Spacer(minLength: 0)
                IconButton(systemImage: "slider.horizontal.3", label: "Library options") { router.sheet = .options }
                IconButton(systemImage: "magnifyingglass", label: "Search") { router.path.append(LibraryRoute.search) }
                if !model.entitled {
                    GetProPill { model.presentPaywall() }
                }
            }
            .overlay {
                Text(AppConfig.name)
                    .font(Theme.Typeface.title3.italic())
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.horizontal, Theme.Size.tapTarget * 2 + Theme.Spacing.md)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            Button {
                router.sheet = .shelfSelect
            } label: {
                HStack(spacing: Theme.Spacing.xxs) {
                    Text(model.library.shelf.title)
                        .font(Theme.Typeface.label)
                    Image(systemName: "chevron.down")
                        .font(.caption2.weight(.bold))
                }
                .foregroundStyle(Theme.muted)
                .padding(.horizontal, Theme.Spacing.sm)
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Shelf: \(model.library.shelf.title)")
            .accessibilityHint("Changes the shelf shown")
        }
        .padding(.horizontal, Theme.Spacing.sm)
        .padding(.top, Theme.Spacing.xxs)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
