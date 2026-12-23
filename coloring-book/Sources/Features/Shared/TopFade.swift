import SwiftUI

/// Paper fading down over the top of full-bleed art, so the status bar stays readable on it.
struct TopFade: View {
    var body: some View {
        LinearGradient(
            stops: [
                .init(color: Theme.background, location: 0),
                .init(color: Theme.background.opacity(0.9), location: 0.45),
                .init(color: Theme.background.opacity(0), location: 1),
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .frame(height: 96)
        .ignoresSafeArea(edges: .top)
        .allowsHitTesting(false)
    }
}
