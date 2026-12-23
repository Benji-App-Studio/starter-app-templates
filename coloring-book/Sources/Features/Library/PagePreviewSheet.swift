import SwiftData
import SwiftUI

/// A page before coloring: the line art, a heart, Share (the blank page, to print) and Color.
/// Pieces already started from this page are listed underneath.
struct PagePreviewSheet: View {
    let page: ColoringPage

    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Artwork.updatedAt, order: .reverse) private var works: [Artwork]
    @State private var canvas: CanvasRequest?
    @State private var showsPaywall = false
    @State private var toast: Toast?

    private var versions: [Artwork] { works.filter { $0.pageID == page.id } }
    private var isLocked: Bool { !model.canColor(page) }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                HStack {
                    CircleButton(
                        systemImage: model.isFavorite(page) ? "heart.fill" : "heart",
                        label: model.isFavorite(page) ? "Remove from favorites" : "Add to favorites",
                        isOn: model.isFavorite(page)
                    ) {
                        if model.toggleFavorite(page) {
                            toast = Toast(text: "Saved to Favorites", systemImage: "heart.fill")
                        }
                    }
                    Spacer()
                    CircleButton(systemImage: "xmark", label: "Close") { dismiss() }
                }

                PageThumbnail(pageID: page.id, maxPixels: 1100)
                    .clipShape(.rect(cornerRadius: Theme.Radius.control))
                    .shadow(color: .black.opacity(0.08), radius: 10, y: 4)

                VStack(spacing: Theme.Spacing.xxs) {
                    Text(page.title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                    Text(subtitle)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                }
                .multilineTextAlignment(.center)

                HStack(spacing: Theme.Spacing.sm) {
                    if let url = PageArt.url(for: page.id), !isLocked {
                        ShareLink(item: url, preview: SharePreview(page.title)) {
                            Text("Share")
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.ink)
                                .frame(maxWidth: .infinity)
                                .frame(height: Theme.Size.primaryButton)
                                .background(Theme.well, in: .capsule)
                        }
                        .buttonStyle(PressStyle())
                    }
                    PillButton(title: isLocked ? "Unlock" : "Color", systemImage: isLocked ? "lock.fill" : nil) {
                        if isLocked {
                            showsPaywall = true
                        } else {
                            canvas = CanvasRequest(source: .page(page))
                        }
                    }
                }

                if !versions.isEmpty {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text("Your versions")
                            .font(Theme.Typeface.callout.weight(.medium))
                            .foregroundStyle(Theme.ink)
                        ScrollView(.horizontal) {
                            HStack(spacing: Theme.Spacing.sm) {
                                ForEach(versions) { work in
                                    Button {
                                        canvas = CanvasRequest(source: .work(work.id))
                                    } label: {
                                        WorkThumbnail(work: work)
                                            .frame(width: 84, height: 84)
                                            .clipShape(.rect(cornerRadius: Theme.Radius.chip))
                                            .overlay {
                                                RoundedRectangle(cornerRadius: Theme.Radius.chip).strokeBorder(Theme.hairline)
                                            }
                                    }
                                    .buttonStyle(PressStyle())
                                    .accessibilityLabel("Continue \(work.title)")
                                }
                            }
                        }
                        .scrollIndicators(.hidden)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(Theme.Spacing.gutter)
        }
        .background(Theme.background)
        .presentationDragIndicator(.visible)
        .sensoryFeedback(.impact(weight: .light), trigger: model.isFavorite(page))
        .toast($toast)
        .canvasCover($canvas)
        .paywallCover($showsPaywall)
    }

    private var subtitle: String {
        let collection = Library.category(of: page)?.title ?? ""
        if Library.daily().id == page.id { return "\(collection) · Free today" }
        return isLocked ? "\(collection) · Needs the subscription" : collection
    }
}
