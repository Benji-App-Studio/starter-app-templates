import SwiftUI

/// A skin in the shop grid: portrait, name, and its price, OWNED or WEARING.
struct SkinTile: View {
    let skin: Skin
    let owned: Bool
    let wearing: Bool
    let action: () -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Theme.Radius.tile, style: .continuous)
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                PetView(skin: skin, pose: .idle, size: Theme.Size.skinArt, breathes: false)
                Text(skin.name)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(Theme.Typeface.fit)
                if wearing {
                    status("WEARING", fill: Theme.sage)
                } else if owned {
                    status("WEAR", fill: Theme.honey)
                } else if let price = skin.price {
                    PriceTag(price: price)
                }
            }
            .padding(Theme.Spacing.sm)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(shape.fill(Theme.cream))
            .overlay(shape.strokeBorder(Theme.ink, lineWidth: Theme.Stroke.ink))
            .background(shape.fill(Theme.ink).offset(y: Theme.Edge.button))
            .contentShape(shape)
            .animation(Motion.quick, value: wearing)
            .animation(Motion.quick, value: owned)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(skin.name.capitalized)
        .accessibilityValue(wearing ? "Wearing" : owned ? "Owned" : skin.price.map { "\($0.amount) pies" } ?? "")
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
