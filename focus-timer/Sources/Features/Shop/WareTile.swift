import SwiftUI

/// One thing on the shop's shelves: its art, its name, and its price or where it stands.
struct WareTile: View {
    let ware: Ware
    /// "WEARING", "IN ROOM": in use now.
    let inUse: String?
    /// "WEAR", "PUT IN ROOM": owned and one tap from use. Nil while it still has a price to pay.
    let ready: String?
    let action: () -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Theme.Radius.tile, style: .continuous)
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                Image(decorative: ware.art)
                    .resizable()
                    .scaledToFit()
                    .frame(height: Theme.Size.skinArt)
                    .frame(maxHeight: .infinity)
                Text(ware.name)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Typeface.fit)
                Group {
                    if let inUse {
                        status(inUse, fill: Theme.sage)
                    } else if let ready {
                        status(ready, fill: Theme.honey)
                    } else if let price = ware.price {
                        PriceTag(price: price)
                    }
                }
                .frame(minHeight: Theme.Size.wareFooter)
            }
            .padding(Theme.Spacing.sm)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(shape.fill(Theme.cream))
            .overlay(shape.strokeBorder(Theme.ink, lineWidth: Theme.Stroke.ink))
            .background(shape.fill(Theme.ink).offset(y: Theme.Edge.button))
            .contentShape(shape)
            .animation(Motion.quick, value: inUse)
            .animation(Motion.quick, value: ready)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(ware.name.capitalized)
        .accessibilityValue((inUse ?? ready)?.capitalized ?? ware.price.map { "\($0.amount) \($0.currency.name.lowercased())" } ?? "")
    }

    private func status(_ text: String, fill: Color) -> some View {
        Text(text)
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.vertical, 2)
            .background(Capsule().fill(fill))
            .overlay(Capsule().strokeBorder(Theme.ink, lineWidth: Theme.Stroke.thin))
    }
}
