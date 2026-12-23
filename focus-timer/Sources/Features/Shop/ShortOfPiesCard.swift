import SwiftUI

/// A look costs more pies than the wallet holds.
struct ShortOfPiesCard: View {
    @Environment(RoomStore.self) private var room
    @Environment(AppModel.self) private var model
    let skin: Skin
    let onPro: () -> Void
    let onClose: () -> Void

    var body: some View {
        // Without Pro the only button is GET PRO, so the X under the board is the way back.
        CardShell(title: "NOT ENOUGH PIES", onClose: model.entitled ? nil : onClose) {
            PetView(skin: skin, pose: .idle, size: Theme.Size.skinArt, breathes: false)
            Text("\(skin.name) COSTS \(skin.price?.amount ?? 0) PIES. YOU HAVE \(room.state.pies).")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            Text(model.entitled ? "EVERY 10 FOCUSED MINUTES BAKES A PIE." : "PIES ARE BAKED WITH PRO.")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.inkSoft)
                .multilineTextAlignment(.center)
            if model.entitled {
                Button("OKAY", action: onClose)
                    .buttonStyle(.compact(.cream))
            } else {
                Button("GET PRO", action: onPro)
                    .buttonStyle(.compact(.coral))
            }
        }
    }
}
