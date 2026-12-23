import SwiftUI

/// A collection opened from Home: a colored header behind its painted cover, the title and what
/// it holds, then its pages.
struct BookSheet: View {
    let category: PageCategory

    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var preview: ColoringPage?

    private var freeCount: Int { category.pages.filter(\.isFree).count }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Image(decorative: category.coverName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 120, height: 160)
                    .clipShape(.rect(cornerRadius: Theme.Radius.chip))
                    .overlay { RoundedRectangle(cornerRadius: Theme.Radius.chip).strokeBorder(.white, lineWidth: 3) }
                    .shadow(color: .black.opacity(0.12), radius: 8, y: 4)
                    .padding(.top, 56)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(category.title)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(model.entitled ? "\(category.pages.count) pages" : "\(category.pages.count) pages, \(freeCount) free")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                }
                Text(category.blurb)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: Theme.Spacing.md)], spacing: Theme.Spacing.md) {
                    ForEach(category.pages) { page in
                        PageTile(page: page) { preview = page }
                    }
                }
                .padding(.top, Theme.Spacing.xs)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(alignment: .top) {
                LinearGradient(colors: category.tint.map { Color(hex: $0) }, startPoint: .topLeading, endPoint: .bottomTrailing)
                    .frame(height: 130)
            }
        }
        .background(Theme.background)
        .overlay(alignment: .topTrailing) {
            CircleButton(systemImage: "xmark", label: "Close") { dismiss() }
                .padding(Theme.Spacing.md)
        }
        .sheet(item: $preview) { page in
            PagePreviewSheet(page: page)
        }
    }
}
