import SwiftUI

/// One choice on the pick card: its price (or OWNED) in the corner, the art, its name under it,
/// outlined in coral when selected.
struct ItemTile: View {
    let item: DecorItem
    let owned: Bool
    let placed: Bool
    let selected: Bool
    let action: () -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Theme.Radius.tile, style: .continuous)
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xxs) {
                // Price (or where it stands) first, top left, the way a shelf tag hangs.
                Group {
                    if placed {
                        tag("IN ROOM")
                    } else if owned {
                        tag("OWNED")
                    } else {
                        PriceTag(price: item.price)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(decorative: item.art)
                    .resizable()
                    .scaledToFit()
                    .frame(height: Theme.Size.tileArt)
                    .frame(maxHeight: .infinity)
                Text(item.name)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .lineLimit(2, reservesSpace: true)
                    .minimumScaleFactor(Theme.Typeface.fit)
            }
            .padding(Theme.Spacing.sm)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(shape.fill(Theme.creamDeep))
            .overlay(shape.strokeBorder(selected ? Theme.coral : Theme.ink, lineWidth: selected ? Theme.Stroke.ink + 1 : Theme.Stroke.thin))
            .contentShape(shape)
            .animation(Motion.quick, value: selected)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(item.name.capitalized)
        .accessibilityValue(placed ? "In the room" : owned ? "Owned" : "\(item.price.amount) \(item.price.currency.name.lowercased())")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func tag(_ text: String) -> some View {
        Text(text)
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.onColor)
            .padding(.horizontal, Theme.Spacing.xs)
            .padding(.vertical, 2)
            .background(Capsule().fill(Theme.sage))
    }
}
