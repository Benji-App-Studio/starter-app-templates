import SwiftUI

/// When the wallet is short: how many more, and the way to get them (focus, or Pro for pies).
struct NotEnoughCard: View {
    @Environment(RoomStore.self) private var room
    @Environment(AppModel.self) private var model
    let ware: Ware
    let onFocus: () -> Void
    let onPro: () -> Void
    let onClose: () -> Void

    var body: some View {
        if let price = ware.price {
            CardShell(title: "NOT ENOUGH \(price.currency.name)", onClose: onClose) {
                PetView(skin: room.skin, pose: .sad, size: Theme.Size.pose * 0.6)
                Text("\(ware.name) NEEDS \(max(0, price.amount - room.balance(price.currency))) MORE \(price.currency.name).")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                if price.currency == .pies {
                    Text(model.entitled ? "EVERY \(Economy.minutesPerPie) FOCUSED MINUTES BAKES A PIE." : "PIES ARE BAKED WITH PRO.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.inkSoft)
                        .multilineTextAlignment(.center)
                }
                if price.currency == .pies && !model.entitled {
                    Button("GET PRO", action: onPro)
                        .buttonStyle(.compact(.coral))
                } else {
                    Button("FOCUS TO BAKE MORE", action: onFocus)
                        .buttonStyle(.compact(.cream))
                }
            }
        }
    }
}
