import SwiftUI

/// The full-width 1pt line between rows inside a dashboard card.
struct CardRule: View {
    var body: some View {
        Rectangle()
            .fill(Theme.hairline)
            .frame(height: 1)
            .accessibilityHidden(true)
    }
}
