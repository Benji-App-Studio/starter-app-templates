import SwiftUI

extension View {
    /// A list or form on the app's own ground: its groups are cards with the page gutter on both sides.
    func listPage() -> some View {
        contentMargins(.horizontal, Theme.Spacing.gutter, for: .scrollContent)
            .scrollContentBackground(.hidden)
            .background(Theme.background)
    }
}
