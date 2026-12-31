import SwiftUI

/// A resting deck: its box, what is in it, and the way back.
struct ArchiveRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let deck: Deck
    let onRestore: () -> Void
    let onDelete: () -> Void

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
        layout {
            HStack(spacing: Theme.Spacing.sm) {
                DeckIcon(cover: deck.cover, size: 48)
                VStack(alignment: .leading, spacing: 2) {
                    Text(deck.name)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text(detail)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            HStack(spacing: Theme.Spacing.xxs) {
                Button(action: onRestore) {
                    Text("Restore")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .frame(minHeight: Theme.Size.tap)
                        .background(Theme.accentSoft, in: .rect(cornerRadius: Theme.Radius.control))
                        .contentShape(.rect)
                }
                Button(action: onDelete) {
                    Label("Delete", systemImage: "trash")
                        .labelStyle(.iconOnly)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Theme.danger)
                        .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                        .contentShape(.rect)
                }
            }
            .buttonStyle(PressStyle())
        }
        .padding(Theme.Spacing.sm)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
    }

    private var detail: String {
        let studied = deck.cards.count { $0.lastReviewed != nil }
        let cards = deck.cards.count == 1 ? "1 card" : "\(deck.cards.count) cards"
        return studied == 0 ? "\(cards), none studied" : "\(cards), \(studied) studied"
    }
}
