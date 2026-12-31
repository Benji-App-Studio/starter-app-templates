import SwiftUI

extension View {
    /// Pads what is not a row inside a form group: timers, choices, the bottle.
    func formBlock(vertical: CGFloat = Theme.Spacing.lg) -> some View {
        frame(maxWidth: .infinity)
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.vertical, vertical)
    }
}
