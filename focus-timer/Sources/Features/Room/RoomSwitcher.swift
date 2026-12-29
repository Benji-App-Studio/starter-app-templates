import SwiftUI

/// The name of the room on show, with an arrow to its neighbours.
struct RoomSwitcher: View {
    let place: RoomPlace
    let onMove: (RoomPlace) -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            arrow("arrowshape.left", to: place.previous)
            Text(place.name)
                .font(Theme.Typeface.label)
                .tracking(Theme.Typeface.tracking)
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.xxs)
                // On short phones the name lies over the room's corner, so it carries its own paper.
                .background(Capsule().fill(Theme.bubble))
                .frame(minWidth: Theme.Size.pairButton)
                .contentTransition(.opacity)
            arrow("arrowshape.right", to: place.next)
        }
        .animation(Motion.quick, value: place)
    }

    /// Keeps its place when there is no neighbour on that side, so the name stays centred.
    @ViewBuilder
    private func arrow(_ symbol: String, to target: RoomPlace?) -> some View {
        if let target {
            Button { onMove(target) } label: {
                ZStack {
                    Image(systemName: "\(symbol).fill").foregroundStyle(Theme.coral)
                    Image(systemName: symbol).foregroundStyle(Theme.ink)
                }
                .font(.system(size: 24, weight: .bold))
                .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Go to the \(target.name.lowercased())")
            .transition(.opacity)
        } else {
            Color.clear.frame(width: Theme.Size.hit, height: Theme.Size.hit)
        }
    }
}
