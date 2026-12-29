import SwiftUI

/// One piece in the decorate tray: its art, and its price until it is owned.
struct TrayTile: View {
    let item: DecorItem
    let owned: Bool
    let selected: Bool
    let action: () -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Theme.Radius.tile, style: .continuous)
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xxs) {
                Image(decorative: item.art)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.trayTile - Theme.Spacing.md, height: Theme.Size.trayTile * 0.7)
                if owned {
                    Image(systemName: "checkmark")
                        .font(.system(size: 13, weight: .black))
                        .foregroundStyle(Theme.sage)
                        .frame(height: 22)
                } else {
                    PriceTag(price: item.price)
                }
            }
            .frame(width: Theme.Size.trayTile, height: Theme.Size.trayTile + Theme.Spacing.xl)
            .background(shape.fill(Theme.creamDeep))
            .overlay(shape.strokeBorder(selected ? Theme.coral : Theme.ink, lineWidth: selected ? Theme.Stroke.ink : Theme.Stroke.thin))
            .contentShape(shape)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(item.name.capitalized)
        .accessibilityValue(owned ? "Owned" : "\(item.price.amount) \(item.price.currency.name.lowercased())")
        .accessibilityAddTraits(selected ? .isSelected : [])
        .accessibilityRemoveTraits(selected ? [] : .isSelected)
    }
}
