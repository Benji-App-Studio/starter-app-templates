import SwiftUI

/// The small ink-ringed dot that carries a tag's colour.
struct TagDot: View {
    let color: Color
    var ring = Theme.ink

    var body: some View {
        Circle()
            .fill(color)
            .overlay(Circle().strokeBorder(ring, lineWidth: Theme.Stroke.thin))
            .frame(width: Theme.Size.tagDot + 4, height: Theme.Size.tagDot + 4)
            .accessibilityHidden(true)
    }
}
