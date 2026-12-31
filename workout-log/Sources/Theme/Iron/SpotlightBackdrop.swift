import SwiftUI

/// The onboarding floor: the background with a soft light from above, so the pages have some depth.
struct SpotlightBackdrop: View {
    var body: some View {
        ZStack {
            Theme.background
            RadialGradient(colors: [Theme.spotlight, .clear], center: .init(x: 0.5, y: 0.12), startRadius: 0, endRadius: 460)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}
