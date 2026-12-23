import SwiftUI

/// The small list that drops from a card's "+" when the card holds several kinds (Feed: Breastfeed,
/// Bottle Feed, Solids, Combo Feed). Art and a serif name on each row.
struct KindChooser: View {
    let kinds: [LogKind]
    let pick: (LogKind) -> Void

    var body: some View {
        VStack(spacing: 0) {
            ForEach(kinds) { kind in
                Button { pick(kind) } label: {
                    HStack(spacing: Theme.Spacing.md) {
                        ArtIcon(name: kind.icon, size: 40)
                        Text(kind.title)
                            .font(Theme.Typeface.rowLabel)
                            .foregroundStyle(Theme.ink)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.row)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                if kind != kinds.last { CardRule().padding(.leading, 72) }
            }
        }
        .padding(.vertical, Theme.Spacing.xxs)
        .frame(width: 280)
        .fixedSize(horizontal: false, vertical: true)
        .presentationCompactAdaptation(.popover)
        .presentationBackground(Theme.surface)
    }
}
