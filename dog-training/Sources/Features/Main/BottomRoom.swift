import SwiftUI

extension EnvironmentValues {
    /// The height of the tab bar and the mini player over a tab's own page.
    @Entry var tabBarRoom: CGFloat = 0
    /// The height of the mini player alone, over a page pushed on top.
    @Entry var miniPlayerRoom: CGFloat = 0
}

/// Keeps the foot of a page clear of the bars that float over it. VoiceOver skips the page of a tab that is not
/// open: this has to be said inside the page's navigation stack, which does not take it from outside.
private struct BottomRoom: ViewModifier {
    @Environment(\.tabBarRoom) private var tabBar
    @Environment(\.miniPlayerRoom) private var miniPlayer
    @Environment(\.pageIsOpen) private var pageIsOpen
    let isPushed: Bool

    func body(content: Content) -> some View {
        content.safeAreaInset(edge: .bottom, spacing: 0) {
            Color.clear
                .frame(height: isPushed ? miniPlayer : tabBar)
                .allowsHitTesting(false)
        }
        .accessibilityHidden(!pageIsOpen)
    }
}

/// A page pushed inside a tab uses the whole screen: the tab bar sinks while it is open.
private struct PushedPage: ViewModifier {
    @Environment(AppModel.self) private var model

    func body(content: Content) -> some View {
        content
            .modifier(BottomRoom(isPushed: true))
            .onAppear { model.pushedPages += 1 }
            .onDisappear { model.pushedPages -= 1 }
    }
}

extension View {
    /// For the scroll view of each tab.
    func tabPage() -> some View { modifier(BottomRoom(isPushed: false)) }
    /// For every page a tab pushes.
    func pushedPage() -> some View { modifier(PushedPage()) }
}
