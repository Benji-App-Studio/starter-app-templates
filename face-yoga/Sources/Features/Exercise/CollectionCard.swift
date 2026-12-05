import SwiftUI

/// A tinted card with a title on top and a picture below: gua sha and skincare collections.
struct CollectionCard: View {
    let title: String
    let detail: String
    let symbol: String
    let art: String
    let tint: Tint
    let isLocked: Bool
    var isWide = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                if isLocked {
                    ProBadge()
                } else {
                    Text(detail).font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
                }
                Spacer(minLength: 0)
                HStack(alignment: .bottom) {
                    Image(systemName: symbol)
                        .font(.footnote)
                        .foregroundStyle(Theme.ink)
                        .frame(width: 32, height: 32)
                        .background(Theme.surface, in: .circle)
                        .accessibilityHidden(true)
                    Spacer(minLength: 0)
                    ArtImage(name: art).frame(width: 92, height: 92)
                }
            }
            .padding(Theme.Spacing.sm)
            .frame(width: isWide ? 220 : 168, height: 200, alignment: .topLeading)
            .background(tint.color, in: .rect(cornerRadius: Theme.Radius.card))
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
        .accessibilityElement(children: .combine)
    }
}
