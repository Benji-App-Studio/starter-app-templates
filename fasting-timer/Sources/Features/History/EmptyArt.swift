import SwiftUI

/// A quiet ring with a short arc and a crescent inside: the night before the first fast.
struct EmptyArt: View {
    var body: some View {
        FastingRing(tickCount: 16, arcLength: 0.15, markerPosition: 0, stroke: Theme.Ring.compactStroke) {
            Image(systemName: "moon.fill")
                .font(Theme.Typeface.stat)
                .foregroundStyle(Theme.muted)
        }
        .frame(width: Theme.Size.emptyArt, height: Theme.Size.emptyArt)
        .accessibilityHidden(true)
    }
}
