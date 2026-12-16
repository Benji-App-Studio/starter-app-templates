import SwiftUI

/// "Are you sure?" before a running batch burns.
struct StopConfirmCard: View {
    @Environment(RoomStore.self) private var room
    let name: String
    let onKeep: () -> Void
    let onStop: () -> Void

    var body: some View {
        CardShell(title: "ARE YOU SURE?") {
            PetView(skin: room.skin, pose: .sad, size: Theme.Size.pose * 0.6, breathes: false)
            Text("\(name)'S COOKIES WILL BURN.\nTHAT WOULD BE SO SAD.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            HStack(spacing: Theme.Spacing.md) {
                Button("KEEP BAKING", action: onKeep)
                    .buttonStyle(.compact(.cream, height: Theme.Size.smallButton, minWidth: Theme.Size.pairButton))
                Button("STOP BAKING", action: onStop)
                    .buttonStyle(.compact(.coral, height: Theme.Size.smallButton, minWidth: Theme.Size.pairButton))
            }
            .padding(.top, Theme.Spacing.xs)
        }
    }
}
