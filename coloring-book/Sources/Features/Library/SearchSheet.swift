import SwiftUI

/// Search the bundled library by page or collection name.
struct SearchSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @State private var preview: ColoringPage?
    @FocusState private var focused: Bool

    private var results: [ColoringPage] { Library.search(text) }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            SheetHeader(title: "Search the Library", onClose: { dismiss() })
            HStack(spacing: Theme.Spacing.xs) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(Theme.muted)
                TextField("Pages and collections", text: $text)
                    .focused($focused)
                    .submitLabel(.search)
                    .autocorrectionDisabled()
                if !text.isEmpty {
                    Button("Clear", systemImage: "xmark.circle.fill") { text = "" }
                        .labelStyle(.iconOnly)
                        .foregroundStyle(Theme.muted)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.primaryButton)
            .background(Theme.surface, in: .capsule)
            .overlay { Capsule().strokeBorder(Theme.hairline) }
            .padding(.horizontal, Theme.Spacing.gutter)

            ScrollView {
                if text.trimmingCharacters(in: .whitespaces).isEmpty {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text("Try a collection")
                            .font(Theme.Typeface.caption.weight(.medium))
                            .foregroundStyle(Theme.secondary)
                        FlowChips(titles: Library.categories.map(\.title)) { text = $0 }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Theme.Spacing.gutter)
                } else if results.isEmpty {
                    ContentUnavailableView.search(text: text)
                        .padding(.top, Theme.Spacing.section)
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: Theme.Spacing.md)], spacing: Theme.Spacing.md) {
                        ForEach(results) { page in
                            PageTile(page: page) { preview = page }
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.bottom, Theme.Spacing.xl)
                }
            }
            .scrollDismissesKeyboard(.immediately)
        }
        .background(Theme.background)
        .onAppear { focused = true }
        .sheet(item: $preview) { page in
            PagePreviewSheet(page: page)
        }
    }
}
