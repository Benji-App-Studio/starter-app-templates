import SwiftUI

/// Pins a compact centred pill near the bottom (or just above the keyboard), over a soft fade of the
/// page so long or large-type pages scroll underneath it.
struct FooterButton: ViewModifier {
    let title: String
    var isEnabled = true
    var isLoading = false
    var tint = Theme.accent
    var foreground = Theme.onAccent
    var fade = Theme.background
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
                .background(alignment: .top) {
                    LinearGradient(colors: [fade.opacity(0), fade.opacity(0.9)], startPoint: .top, endPoint: .center)
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                }
        }
    }
}

extension View {
    func footerButton(_ title: String, isEnabled: Bool = true, isLoading: Bool = false, tint: Color = Theme.accent, foreground: Color = Theme.onAccent, fade: Color = Theme.background, action: @escaping () -> Void) -> some View {
        modifier(FooterButton(title: title, isEnabled: isEnabled, isLoading: isLoading, tint: tint, foreground: foreground, fade: fade, action: action))
    }
}
