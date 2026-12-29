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
                .foregroundStyle(Theme.onSky)
                .frame(minWidth: Theme.Size.pairButton)
                .contentTransition(.opacity)
            arrow("arrowshape.right", to: place.next)
        }
        .animation(Motion.quick, value: place)
    }

    private func arrow(_ symbol: String, to target: RoomPlace?) -> some View {
        Button { if let target { onMove(target) } } label: {
            ZStack {
                Image(systemName: "\(symbol).fill").foregroundStyle(Theme.coral)
                Image(systemName: symbol).foregroundStyle(Theme.ink)
            }
            .font(.system(size: 24, weight: .bold))
            .frame(width: Theme.Size.hit, height: Theme.Size.hit)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
        .disabled(target == nil)
        .opacity(target == nil ? 0 : 1)
        .accessibilityLabel(target.map { "Go to the \($0.name.lowercased())" } ?? "")
        .accessibilityHidden(target == nil)
    }
}
