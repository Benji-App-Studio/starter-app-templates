import SwiftUI

/// Two blurred washes of violet and peach behind an illustration or a claim. Static, no motion.
struct SoftGlow: View {
    var size: CGFloat = 280

    var body: some View {
        ZStack {
            Circle()
                .fill(Theme.accent.opacity(0.16))
                .frame(width: size * 0.8, height: size * 0.8)
                .offset(x: size * 0.16, y: size * 0.06)
            Circle()
                .fill(Theme.peach.opacity(0.22))
                .frame(width: size * 0.62, height: size * 0.62)
                .offset(x: -size * 0.2, y: -size * 0.1)
        }
        .blur(radius: size * 0.2)
        .frame(width: size, height: size)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
