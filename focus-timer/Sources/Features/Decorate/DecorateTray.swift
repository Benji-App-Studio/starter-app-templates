import SwiftUI

/// Decorate mode's tray: the pieces for the spot in hand. Tapping one shows it in the room at once.
/// An owned piece is simply there; a new one is tried on until it is bought or left.
struct DecorateTray: View {
    @Environment(RoomStore.self) private var room
    let slot: RoomSlot
    /// A piece on trial, not owned yet.
    let trying: DecorItem?
    let onPick: (DecorItem?) -> Void
    let onBuy: (DecorItem) -> Void
    let onDone: () -> Void

    var body: some View {
        let shape = UnevenRoundedRectangle(topLeadingRadius: Theme.Radius.card, topTrailingRadius: Theme.Radius.card, style: .continuous)
        VStack(spacing: Theme.Spacing.sm) {
            Text(slot.title)
                .font(Theme.Typeface.label)
                .tracking(Theme.Typeface.tracking)
                .foregroundStyle(Theme.inkSoft)
                .contentTransition(.opacity)
                .padding(.top, Theme.Spacing.sm)
            ScrollView(.horizontal) {
                HStack(spacing: Theme.Spacing.xs) {
                    emptyTile
                    ForEach(Catalog.items(for: slot)) { item in
                        TrayTile(item: item, owned: room.owns(.item(item)), selected: item == shown) { onPick(item) }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, 2)
            }
            .scrollIndicators(.hidden)
            .id(slot)
            .transition(.opacity)
            Group {
                if let trying {
                    HStack(spacing: Theme.Spacing.sm) {
                        Button("PUT IT BACK") { onPick(room.item(in: slot, of: room.state.place)) }
                            .buttonStyle(.pair(.cream))
                        Button { onBuy(trying) } label: {
                            HStack(spacing: Theme.Spacing.xs) {
                                Text("BUY")
                                PriceTag(price: trying.price, tint: Theme.onColor)
                            }
                        }
                        .buttonStyle(.pair(.sage))
                        .accessibilityLabel("Buy for \(trying.price.amount) \(trying.price.currency.name.lowercased())")
                    }
                    .frame(maxWidth: Theme.Size.pairButton * 2 + Theme.Spacing.sm)
                } else {
                    Button("DONE", action: onDone)
                        .buttonStyle(.compact(.coral, height: Theme.Size.smallButton))
                }
            }
            .transition(.opacity)
        }
        .padding(.bottom, Theme.Spacing.xs)
        .frame(maxWidth: .infinity)
        .background {
            shape.fill(Theme.cream)
                .overlay(shape.stroke(Theme.ink, lineWidth: Theme.Stroke.ink))
                // Its sides and foot run off the screen, so only the curved top shows its line.
                .padding(.horizontal, -Theme.Stroke.ink)
                .padding(.bottom, -Theme.Size.bottomArea)
        }
        .animation(Motion.quick, value: slot)
        .animation(Motion.quick, value: trying)
        .sensoryFeedback(.selection, trigger: slot)
    }

    private var shown: DecorItem? { trying ?? room.item(in: slot, of: room.state.place) }

    private var emptyTile: some View {
        let shape = RoundedRectangle(cornerRadius: Theme.Radius.tile, style: .continuous)
        let isPicked = shown == nil
        return Button { onPick(nil) } label: {
            VStack(spacing: Theme.Spacing.xxs) {
                Image(systemName: "circle.slash")
                    .font(.system(size: 24, weight: .bold))
                    .frame(height: Theme.Size.trayTile * 0.7)
                Text("NOTHING").font(Theme.Typeface.aside)
            }
            .foregroundStyle(Theme.inkSoft)
            .frame(width: Theme.Size.trayTile, height: Theme.Size.trayTile + Theme.Spacing.xl)
            .background(shape.fill(Theme.creamDeep))
            .overlay(shape.strokeBorder(isPicked ? Theme.coral : Theme.ink, lineWidth: isPicked ? Theme.Stroke.ink : Theme.Stroke.thin))
            .contentShape(shape)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Leave this spot empty")
        .accessibilityAddTraits(isPicked ? .isSelected : [])
        .accessibilityRemoveTraits(isPicked ? [] : .isSelected)
    }
}
