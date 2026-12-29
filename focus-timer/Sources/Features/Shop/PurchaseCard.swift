import SwiftUI

/// The chosen piece, look or room, big, with where it goes and a BUY button showing its price.
struct PurchaseCard: View {
    @Environment(RoomStore.self) private var room
    let ware: Ware
    let onBuy: () -> Void
    let onCancel: () -> Void

    var body: some View {
        CardShell(title: ware.name) {
            art
            Text(ware.note)
                .font(Theme.Typeface.headline)
                .tracking(Theme.Typeface.tracking)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            if let price = ware.price {
                Text("YOU HAVE \(room.balance(price.currency)) \(price.currency.name)")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.inkSoft)
                Button(action: onBuy) {
                    HStack(spacing: Theme.Spacing.sm) {
                        Text("BUY")
                        PriceTag(price: price, tint: Theme.onColor)
                    }
                }
                .buttonStyle(.compact(.sage))
                .accessibilityLabel("Buy for \(price.amount) \(price.currency.name.lowercased())")
            }
            Button("CANCEL", action: onCancel)
                .buttonStyle(.compact(.coral, height: Theme.Size.smallButton, minWidth: Theme.Size.pairButton))
        }
    }

    @ViewBuilder
    private var art: some View {
        if case .skin(let skin) = ware {
            PetView(skin: skin, pose: .idle, size: Theme.Size.pose * 0.8)
        } else {
            Image(decorative: ware.art)
                .resizable()
                .scaledToFit()
                .frame(height: Theme.Size.tileArt * 1.9)
                .accessibilityHidden(true)
        }
    }
}
