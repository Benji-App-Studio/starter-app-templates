import SwiftUI

/// A short card-coloured fade at the bottom of a scrolling list, so the last row slips under the
/// button below it instead of being cut.
struct FadeEdge: View {
    var body: some View {
        LinearGradient(colors: [Theme.card.opacity(0), Theme.card], startPoint: .top, endPoint: .bottom)
            .frame(height: Theme.Spacing.xl)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
