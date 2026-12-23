import SwiftUI

/// The fixed dusk gradient with a soft coral glow low on the screen. Onboarding, paywall, player.
struct DuskBackground: View {
    var body: some View {
        ZStack {
            Theme.Dusk.gradient
            RadialGradient(
                colors: [Theme.Dusk.coral.opacity(0.35), .clear],
                center: .init(x: 0.5, y: 1.05), startRadius: 10, endRadius: 420)
        }
        .ignoresSafeArea()
    }
}
