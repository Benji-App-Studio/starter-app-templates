import SwiftUI

/// A round + over a free slot in decorate mode; a small swap mark over a filled one.
struct SlotMarker: View {
    let filled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: filled ? "arrow.triangle.2.circlepath" : "plus")
                .font(.system(size: filled ? 15 : 18, weight: .black))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.marker - 8, height: Theme.Size.marker - 8)
                .background(Circle().fill(Theme.markerFill))
                .overlay(Circle().strokeBorder(Theme.sage, lineWidth: Theme.Stroke.ink))
                .frame(width: Theme.Size.marker, height: Theme.Size.marker)
                .contentShape(Circle())
        }
        .buttonStyle(PressStyle())
    }
}
