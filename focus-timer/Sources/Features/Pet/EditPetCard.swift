import SwiftUI

/// Edit the pet: flip through skins with the arrows, rename it, SAVE. A skin not owned yet shows a
/// lock and sends you to the shop.
struct EditPetCard: View {
    @Environment(RoomStore.self) private var room
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let onShop: () -> Void
    let onClose: () -> Void
    @State private var index = 0
    /// Which way the last arrow went, so the next look slides in from that side.
    @State private var forward = true
    @State private var name = ""
    @FocusState private var nameFocused: Bool

    var body: some View {
        CardShell(title: "EDIT \(room.petName)") {
            Text(skin.name)
                .font(Theme.Typeface.label)
                .tracking(Theme.Typeface.tracking)
                .foregroundStyle(Theme.inkSoft)
                .contentTransition(.opacity)
            HStack(spacing: Theme.Spacing.sm) {
                arrow("arrowshape.left", label: "Previous look", enabled: index > 0) { forward = false; index -= 1 }
                ZStack {
                    PetView(skin: skin, pose: .idle, size: Theme.Size.pose * 0.75)
                        .opacity(owned ? 1 : Theme.Opacity.locked)
                        .id(index)
                        .transition(Motion.carouselTransition(forward: forward, reduceMotion: reduceMotion))
                    if !owned {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 34, weight: .bold))
                            .foregroundStyle(Theme.coral)
                            .padding(Theme.Spacing.sm)
                            .background(Circle().fill(Theme.cream))
                            .overlay(Circle().strokeBorder(Theme.ink, lineWidth: Theme.Stroke.thin))
                            .accessibilityLabel("Locked")
                            .transition(Motion.popTransition(from: Motion.badgeFrom, reduceMotion: reduceMotion))
                    }
                }
                .frame(maxWidth: .infinity)
                arrow("arrowshape.right", label: "Next look", enabled: index < Catalog.skins.count - 1) { forward = true; index += 1 }
            }
            NameField(text: $name, focused: $nameFocused)
            HStack(spacing: Theme.Spacing.md) {
                Button("CANCEL", action: onClose)
                    .buttonStyle(.compact(.coral, height: Theme.Size.smallButton, minWidth: Theme.Size.pairButton))
                if owned {
                    Button("SAVE", action: save)
                        .buttonStyle(.compact(.cream, height: Theme.Size.smallButton, minWidth: Theme.Size.pairButton))
                } else {
                    Button("SEE IN SHOP", action: onShop)
                        .buttonStyle(.compact(.honey, height: Theme.Size.smallButton, minWidth: Theme.Size.pairButton))
                }
            }
            .padding(.top, Theme.Spacing.xs)
        }
        .animation(Motion.quick, value: index)
        .sensoryFeedback(.selection, trigger: index)
        .onAppear {
            name = room.petName
            index = Catalog.skins.firstIndex(of: room.skin) ?? 0
        }
    }

    private var skin: Skin { Catalog.skins[index] }
    private var owned: Bool { room.owns(skin) }

    private func save() {
        room.rename(name)
        room.state.skin = skin.id
        onClose()
    }

    private func arrow(_ symbol: String, label: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            // A coral arrowhead with a plum outline: the filled symbol under its outline.
            ZStack {
                Image(systemName: "\(symbol).fill").foregroundStyle(Theme.coral)
                Image(systemName: symbol).foregroundStyle(Theme.ink)
            }
            .font(.system(size: 34, weight: .bold))
            .frame(width: Theme.Size.hit, height: Theme.Size.hit)
        }
        .buttonStyle(PressStyle())
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0)
        .accessibilityLabel(label)
    }
}
