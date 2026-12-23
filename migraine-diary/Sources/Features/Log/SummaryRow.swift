import SwiftUI

/// One section of the summary: the step's symbol and name, the pictures of what was picked, what
/// was recorded in words, and a chevron to edit.
struct SummaryRow: View {
    let step: LogStep
    let value: String
    var items: [ItemRef] = []
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                Image(systemName: step.symbol)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.accent)
                    .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                    .background(Theme.accent.opacity(Theme.tintOpacity), in: .rect(cornerRadius: Theme.Radius.small))
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(step.title)
                        .font(Theme.Typeface.caption.weight(.semibold))
                        .foregroundStyle(Theme.muted)
                    if !items.isEmpty {
                        pictures
                    }
                    Text(value)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(Theme.Typeface.caption.weight(.semibold))
                    .foregroundStyle(Theme.faint)
                    .padding(.top, Theme.Spacing.sm)
            }
            .card(padding: Theme.Spacing.sm)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityHint("Edit")
    }

    /// Up to six pictures on small plates, then how many more.
    private var pictures: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            ForEach(items.prefix(Theme.Size.miniArtLimit)) { item in
                ItemArt(uid: item.uid, symbol: item.symbol, size: Theme.Size.miniArt * Theme.Size.itemArtScale * 1.3,
                        tint: Theme.accent)
                    .frame(width: Theme.Size.miniArt + Theme.Spacing.xs, height: Theme.Size.miniArt + Theme.Spacing.xs)
                    .background(Theme.plate, in: .circle)
            }
            if items.count > Theme.Size.miniArtLimit {
                Text("+\(items.count - Theme.Size.miniArtLimit)")
                    .font(Theme.Typeface.badge.monospacedDigit())
                    .foregroundStyle(Theme.muted)
                    .padding(.leading, Theme.Spacing.xxs)
            }
        }
        .accessibilityHidden(true)
    }
}
