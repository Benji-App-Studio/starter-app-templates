import SwiftUI

/// The present in a new bakery: a few cookies for the first piece of furniture.
struct GiftCard: View {
    @Environment(RoomStore.self) private var room
    let onOpen: () -> Void

    var body: some View {
        CardShell(title: "A LITTLE WELCOME GIFT") {
            PetView(skin: room.skin, pose: .happy, size: Theme.Size.pose * 0.7)
            PriceTag(price: .cookies(Economy.welcomeGift.cookies))
                .scaleEffect(1.5)
                .padding(.vertical, Theme.Spacing.xs)
            Text("MY ROOM IS A BIT EMPTY. PICK THE FIRST PIECE WITH ME?")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            Button("LET'S DECORATE", action: onOpen)
                .buttonStyle(.compact(.sage))
        }
    }
}
