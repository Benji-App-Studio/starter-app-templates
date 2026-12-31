import SwiftUI

/// The page closing under the tab bar, down to the edge of the screen, so rows sink away behind it
/// instead of showing through the glass.
struct TabBarGround: View {
    var body: some View {
        Color.clear
            .frame(height: Theme.Size.tabBar + Theme.Spacing.lg)
            .background(LinearGradient(stops: [.init(color: Theme.background.opacity(0), location: 0),
                                               .init(color: Theme.background.opacity(0.94), location: 0.45),
                                               .init(color: Theme.background, location: 0.7)],
                                       startPoint: .top, endPoint: .bottom), ignoresSafeAreaEdges: .bottom)
            .allowsHitTesting(false)
    }
}
