import SwiftUI

/// An article: title, tag, cover and text. The heart saves a like on this phone; share sends the
/// title and text through the system share sheet.
struct ArticleView: View {
    let article: Article

    @Environment(AppModel.self) private var model

    private var isLiked: Bool { model.likes.contains(article.id) }
    private var shareText: String {
        ([article.title] + article.paragraphs.map { $0.hasPrefix("# ") ? String($0.dropFirst(2)) : $0 }).joined(separator: "\n\n")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text(article.title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Pill(text: article.tag, fill: Theme.accentSoft, ink: Theme.accent)
                if let art = article.art {
                    Image(decorative: art)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity)
                        .frame(maxHeight: 240)
                        .background(article.tint.color, in: .rect(cornerRadius: Theme.Radius.card))
                        .clipShape(.rect(cornerRadius: Theme.Radius.card))
                        .accessibilityHidden(true)
                }
                ForEach(article.paragraphs, id: \.self) { paragraph in
                    if paragraph.hasPrefix("# ") {
                        Text(paragraph.dropFirst(2))
                            .font(Theme.Typeface.title3)
                            .foregroundStyle(Theme.ink)
                            .padding(.top, Theme.Spacing.xs)
                            .accessibilityAddTraits(.isHeader)
                    } else {
                        Text(paragraph)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.ink)
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(Theme.Spacing.gutter)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(isLiked ? "Unlike" : "Like", systemImage: isLiked ? "heart.fill" : "heart") {
                    model.toggleLike(article.id)
                }
                .tint(isLiked ? Theme.accent : Theme.ink)
                .contentTransition(.symbolEffect(.replace))
            }
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: shareText) { Label("Share", systemImage: "square.and.arrow.up") }
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: isLiked)
    }
}
