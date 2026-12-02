import SwiftUI

/// A printed rule. `drawn` false hides it at zero width so it can draw across once from the leading edge.
struct LabelRule: View {
    var weight: CGFloat = Theme.Rule.hair
    var color: Color = Theme.ink
    var drawn = true

    var body: some View {
        Rectangle()
            .fill(color)
            .frame(height: weight)
            .frame(maxWidth: .infinity)
            .scaleEffect(x: drawn ? 1 : 0, y: 1, anchor: .leading)
            .accessibilityHidden(true)
    }
}
