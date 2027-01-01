import SwiftUI

extension EnvironmentValues {
    /// The height the floating tab bar covers at the foot of a page.
    @Entry var tabBarRoom: CGFloat = 0
}

/// Where a tab's page stands: in the window, or beside it on the left or the right.
struct TabPlace: ViewModifier {
    let place: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .visualEffect { [place, reduceMotion] effect, proxy in
                effect.offset(x: reduceMotion ? 0 : Double(place) * (proxy.size.width + 20))
            }
            .opacity(reduceMotion && place != 0 ? 0 : 1)
            .allowsHitTesting(place == 0)
            .accessibilityHidden(place != 0)
    }
}

/// Keeps the page color behind the clock once the page is scrolled, and the last card clear of the tab bar.
private struct TabPage: ViewModifier {
    @Environment(\.tabBarRoom) private var room
    @State private var isScrolled = false
    let coverAfter: CGFloat

    func body(content: Content) -> some View {
        content
            .contentMargins(.bottom, room + Theme.Spacing.md, for: .scrollContent)
            .onScrollGeometryChange(for: Bool.self) { [coverAfter] geometry in
                geometry.contentOffset.y + geometry.contentInsets.top > coverAfter
            } action: { _, scrolled in isScrolled = scrolled }
            .overlay(alignment: .top) {
                Color.clear.frame(height: 0)
                    .background(alignment: .bottom) { Theme.page.opacity(0.94).ignoresSafeArea(edges: .top) }
                    .overlay(alignment: .top) {
                        LinearGradient(colors: [Theme.page.opacity(0.94), Theme.page.opacity(0)], startPoint: .top, endPoint: .bottom).frame(height: 14)
                    }
                    .allowsHitTesting(false)
                    .opacity(isScrolled ? 1 : 0)
                    .animation(Motion.quick, value: isScrolled)
            }
    }
}

extension View {
    /// For the scroll view of each tab. `coverAfter`: how far to scroll before the clock gets its own ground.
    func tabPage(coverAfter: CGFloat = 4) -> some View { modifier(TabPage(coverAfter: coverAfter)) }
}
