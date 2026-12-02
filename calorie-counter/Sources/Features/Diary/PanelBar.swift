import SwiftUI

/// A flat bar that fills from the leading edge to `fraction` (capped at 1) over a quiet track.
struct PanelBar: View {
    let fraction: Double
    let color: Color

    var body: some View {
        Rectangle()
            .fill(Theme.track)
            .frame(height: Theme.Size.panelBar)
            .overlay(alignment: .leading) {
                Rectangle()
                    .fill(color)
                    .scaleEffect(x: min(max(fraction, 0), 1), y: 1, anchor: .leading)
            }
            .accessibilityHidden(true)
    }
}
