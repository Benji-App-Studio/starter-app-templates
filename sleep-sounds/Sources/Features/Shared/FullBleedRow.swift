import SwiftUI

/// Lets a horizontal row inside the page's gutter scroll from screen edge to screen edge,
/// while its first and last items still line up with the gutter.
struct FullBleedRow: ViewModifier {
    func body(content: Content) -> some View {
        content
            .contentMargins(.horizontal, Theme.Spacing.gutter, for: .scrollContent)
            .padding(.horizontal, -Theme.Spacing.gutter)
    }
}

extension View {
    func fullBleedRow() -> some View {
        modifier(FullBleedRow())
    }
}
