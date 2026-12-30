import SwiftUI

/// Pins a compact centred pill near the bottom (or just above the keyboard). Long or large-type pages
/// scroll underneath it. It stands still when the page turns.
struct FooterButton: ViewModifier {
    let title: String
    var isEnabled = true
    var isLoading = false
    var tint = Theme.accent
    var foreground = Theme.onAccent
    let action: () -> Void

    func body(content: Content) -> some View {
        // A safe-area bar (not an inset) so scroll views under it get the system soft edge: text that
        // scrolls beneath the pill blurs away instead of showing through, even over the sky art.
        content.safeAreaBar(edge: .bottom, spacing: 0) {
            PrimaryButton(title: title, tint: tint, foreground: foreground, isLoading: isLoading, isEnabled: isEnabled, isCompact: true, action: action)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.lg)
                .padding(.bottom, Theme.Spacing.sm)
                .frame(maxWidth: .infinity)
                // Stops growing at the largest standard size, like every pinned control, so pages
                // keep their room at accessibility sizes and every pill matches.
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .gustStill()
        }
    }
}

extension View {
    func footerButton(_ title: String, isEnabled: Bool = true, isLoading: Bool = false, tint: Color = Theme.accent, foreground: Color = Theme.onAccent, action: @escaping () -> Void) -> some View {
        modifier(FooterButton(title: title, isEnabled: isEnabled, isLoading: isLoading, tint: tint, foreground: foreground, action: action))
    }
}
