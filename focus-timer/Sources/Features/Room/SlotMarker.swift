import SwiftUI

/// A spot to furnish in decorate mode: a + where it is free, a small dot where something stands, so
/// the pieces stay in view. The spot in hand is coral.
struct SlotMarker: View {
    let filled: Bool
    let selected: Bool
    let action: () -> Void

    var body: some View {
        let side = filled ? Theme.Size.marker * 0.4 : Theme.Size.marker - 12
        Button(action: action) {
            Image(systemName: "plus")
                .font(.system(size: 16, weight: .black))
                .foregroundStyle(selected ? Theme.onColor : Theme.ink)
                .opacity(filled ? 0 : 1)
                .frame(width: side, height: side)
                .background(Circle().fill(selected ? Theme.coral : Theme.markerFill))
                .overlay(Circle().strokeBorder(selected ? Theme.ink : Theme.sage, lineWidth: Theme.Stroke.ink))
                .frame(width: Theme.Size.marker, height: Theme.Size.marker)
                .contentShape(Circle())
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: selected)
    }
}
