import SwiftUI

/// The chosen piece, big, with where it goes and a PURCHASE button showing its price.
struct PurchaseCard: View {
    @Environment(RoomStore.self) private var room
    let item: DecorItem
    let onBuy: () -> Void
    let onCancel: () -> Void

    var body: some View {
        CardShell(title: item.name) {
            Text(item.slot.title)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.inkSoft)
            Image(decorative: item.art)
                .resizable()
                .scaledToFit()
                .frame(height: Theme.Size.tileArt * 1.8)
                .accessibilityHidden(true)
            Text("YOU HAVE \(room.balance(item.price.currency)) \(item.price.currency.name)")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.inkSoft)
            Button(action: onBuy) {
                HStack(spacing: Theme.Spacing.sm) {
                    Text("BUY")
                    PriceTag(price: item.price, tint: Theme.onColor)
                }
            }
            .buttonStyle(.ink(.sage))
            .accessibilityLabel("Buy for \(item.price.amount) \(item.price.currency.name.lowercased())")
            Button("CANCEL", action: onCancel)
                .buttonStyle(.ink(.coral, height: Theme.Size.smallButton))
        }
    }
}
