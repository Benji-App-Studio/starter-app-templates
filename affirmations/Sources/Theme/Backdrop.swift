import SwiftUI

/// The paper behind onboarding, the paywall and quiet sheets: ivory with a marigold wash in one
/// corner and sage in the other. Drawn with gradients, so it costs nothing to keep on screen.
struct Backdrop: View {
    var body: some View {
        ZStack {
            Theme.background
            RadialGradient(colors: [Theme.petal.opacity(0.9), Theme.petal.opacity(0)],
                           center: .topTrailing, startRadius: 0, endRadius: 420)
            RadialGradient(colors: [Theme.sage.opacity(0.9), Theme.sage.opacity(0)],
                           center: .bottomLeading, startRadius: 0, endRadius: 460)
        }
        .ignoresSafeArea()
    }
}
