import SwiftUI

/// The oven's warm light behind the pet while a batch bakes, rising and falling very slowly. It dims
/// while the session is paused and holds still under Reduce Motion.
struct OvenGlow: View {
    let isOn: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var bright = false

    var body: some View {
        Circle()
            .fill(RadialGradient(
                colors: [Theme.glow.opacity(Theme.Opacity.warmth), Theme.glow.opacity(0)],
                center: .center, startRadius: 0, endRadius: Theme.Size.focusPet * 0.85
            ))
            .frame(width: Theme.Size.focusPet * 1.7, height: Theme.Size.focusPet * 1.7)
            .opacity(bright ? 1 : 0.7)
            .animation(reduceMotion ? nil : Motion.breathe, value: bright)
            .opacity(isOn ? 1 : 0.25)
            .animation(Motion.tint, value: isOn)
            .onAppear { bright = true }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
