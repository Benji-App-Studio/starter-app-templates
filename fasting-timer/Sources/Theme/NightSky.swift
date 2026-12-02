import SwiftUI

/// The one background: a single hue darkening toward the top. `dawn` (0...1) lifts the horizon
/// as a fast runs, so a long fast ends on a lighter sky. It follows data and never loops.
struct NightSky: View {
    var dawn: Double = 0

    var body: some View {
        LinearGradient(
            colors: [Theme.background, Theme.horizon.mix(with: Theme.dawn, by: min(max(dawn, 0), 1))],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
        .animation(Motion.ring, value: dawn)
        .accessibilityHidden(true)
    }
}
