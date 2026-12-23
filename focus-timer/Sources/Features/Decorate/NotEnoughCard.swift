import SwiftUI

/// When the wallet is short: how many more, and the way to get them (focus, or Pro for pies).
struct NotEnoughCard: View {
    @Environment(RoomStore.self) private var room
    @Environment(AppModel.self) private var model
    let item: DecorItem
    let onFocus: () -> Void
    let onPro: () -> Void
    let onClose: () -> Void

    var body: some View {
        CardShell(title: "NOT ENOUGH \(item.price.currency.name)", onClose: onClose) {
            PetView(skin: room.skin, pose: .think, size: Theme.Size.pose * 0.6, breathes: false)
            Text("\(item.name) NEEDS \(short) MORE \(item.price.currency.name).")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            if item.price.currency == .pies && !model.entitled {
                Text("PIES ARE BAKED WITH PRO.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.inkSoft)
                Button("GET PRO", action: onPro)
                    .buttonStyle(.compact(.coral))
            } else {
                Button("FOCUS TO BAKE MORE", action: onFocus)
                    .buttonStyle(.compact(.cream))
            }
        }
    }

    private var short: Int {
        max(0, item.price.amount - room.balance(item.price.currency))
    }
}
