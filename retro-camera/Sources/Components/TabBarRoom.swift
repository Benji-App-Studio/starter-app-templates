import SwiftUI

/// Keeps the foot of a tab's page clear of the tab bar. It goes on the page itself, so a page pushed on
/// top of it can use the whole screen.
struct TabBarRoom: ViewModifier {
    @Environment(\.tabBarRoom) private var room

    func body(content: Content) -> some View {
        content.safeAreaInset(edge: .bottom, spacing: 0) {
            Color.clear
                .frame(height: room)
                .allowsHitTesting(false)
        }
    }
}
