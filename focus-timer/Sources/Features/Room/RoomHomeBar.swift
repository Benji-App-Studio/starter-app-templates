import SwiftUI

/// The idle bottom bar: the book and the shop cart, the FOCUS! board, and a stack of the paint
/// roller, the pet and the settings cog.
struct RoomHomeBar: View {
    @Environment(RoomStore.self) private var room
    let onBook: () -> Void
    let onShop: () -> Void
    let onFocus: () -> Void
    let onDecorate: () -> Void
    let onPet: () -> Void
    let onSettings: () -> Void

    var body: some View {
        HStack(alignment: .bottom, spacing: Theme.Spacing.sm) {
            VStack(spacing: Theme.Spacing.sm) {
                ArtButton(art: "icon-book", size: Theme.Size.stackIcon, label: "Bakery book", action: onBook)
                ArtButton(art: "icon-shop", size: Theme.Size.barIcon, label: "Shop", action: onShop)
            }
            Spacer(minLength: 0)
            FocusBoardButton(title: "FOCUS!", action: onFocus)
            Spacer(minLength: 0)
            VStack(spacing: Theme.Spacing.xxs) {
                ArtButton(art: "icon-decorate", size: Theme.Size.stackIcon, label: "Decorate the room", action: onDecorate)
                Button(action: onPet) {
                    PetView(skin: room.skin, pose: .idle, size: Theme.Size.stackIcon, moves: false)
                        .frame(minWidth: Theme.Size.hit, minHeight: Theme.Size.hit)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Edit \(room.petName.capitalized)")
                ArtButton(art: "icon-settings", size: Theme.Size.stackIcon, label: "Settings", action: onSettings)
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
    }
}
