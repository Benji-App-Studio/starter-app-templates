import SwiftData
import SwiftUI

/// A Daily Zen card: a painted header with its title, the words, and share, folder and bookmark actions.
struct ZenCardView: View {
    let card: ZenCard
    @Binding var toast: Toast?
    @Environment(\.modelContext) private var context
    @Query private var saved: [ZenBookmark]

    init(card: ZenCard, toast: Binding<Toast?>) {
        self.card = card
        _toast = toast
        let key = card.key
        _saved = Query(filter: #Predicate<ZenBookmark> { $0.key == key })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Image(card.kind.art)
                .resizable()
                .scaledToFill()
                .frame(height: 140)
                .frame(maxWidth: .infinity)
                .clipped()
                .overlay(alignment: .bottomLeading) {
                    Text(card.kind.title.uppercased())
                        .font(Theme.Typeface.label)
                        .tracking(1)
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .padding(.vertical, Theme.Spacing.xxs + 2)
                        .background(Theme.surface, in: .capsule)
                        .padding(Theme.Spacing.sm)
                }
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                switch card.kind {
                case .quote, .motivation:
                    Text("\u{201C}\(card.text)\u{201D}")
                        .font(Theme.Typeface.quote)
                        .foregroundStyle(Theme.ink)
                    Text("\u{2014} \(card.detail)")
                        .font(Theme.Typeface.subheadline.weight(.medium))
                        .foregroundStyle(Theme.secondary)
                case .letter, .reframe:
                    Text(card.detail)
                        .font(Theme.Typeface.subheadline.weight(.medium))
                        .foregroundStyle(Theme.secondary)
                    Text(card.text)
                        .font(Theme.Typeface.quote)
                        .foregroundStyle(Theme.ink)
                }
                actions
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(Theme.Spacing.md)
        }
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .clipShape(.rect(cornerRadius: Theme.Radius.card))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.card).strokeBorder(Theme.hairline)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(card.kind.title)
    }

    private var actions: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ShareLink(item: card.shareText) {
                Image(systemName: card.kind == .letter ? "paperplane" : "square.and.arrow.up")
                    .font(.title3)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .accessibilityLabel(card.kind == .letter ? "Send to a friend" : "Share")
            AddToFolderMenu(text: card.text) { folder in
                toast = Toast(symbol: "folder.badge.plus", message: "Added to \(folder)")
            }
            Spacer()
            Button(action: toggleBookmark) {
                Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                    .font(.title3)
                    .foregroundStyle(isSaved ? Theme.accent : Theme.secondary)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle(scale: 0.9))
            .accessibilityLabel(isSaved ? "Remove bookmark" : "Bookmark")
            .sensoryFeedback(.selection, trigger: isSaved)
        }
        .foregroundStyle(Theme.accent)
    }

    private var isSaved: Bool { !saved.isEmpty }

    private func toggleBookmark() {
        if let bookmark = saved.first {
            context.delete(bookmark)
        } else {
            context.insert(ZenBookmark(key: card.key, text: card.text, author: card.detail))
            toast = Toast(symbol: "bookmark.fill", message: "Saved to bookmarks")
        }
    }
}
