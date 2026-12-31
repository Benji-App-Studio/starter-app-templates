import SwiftUI

/// The drawn bottle with milk in it. The level follows the amount, and the surface tips once and settles.
struct MilkBottle: View {
    /// A full bottle in millilitres.
    static let full = 240.0
    /// How much of the drawing's height the body takes.
    static let bodyShare = 0.62

    /// 0 empty, 1 full.
    let level: Double
    let color: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Image("art-bottle")
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .overlay {
                GeometryReader { proxy in
                    let size = proxy.size
                    Color.clear
                        .overlay {
                            KeyframeAnimator(initialValue: 0.0, trigger: reduceMotion ? 0 : level) { tilt in
                                MilkSurface(level: level, tilt: tilt).fill(color)
                            } keyframes: { _ in
                                CubicKeyframe(0.05, duration: 0.14)
                                CubicKeyframe(-0.03, duration: 0.2)
                                CubicKeyframe(0, duration: 0.24)
                            }
                        }
                        .frame(width: size.width * 0.9, height: size.height * Self.bodyShare)
                        .clipShape(.rect(topLeadingRadius: size.width * 0.12, bottomLeadingRadius: size.width * 0.17,
                                         bottomTrailingRadius: size.width * 0.17, topTrailingRadius: size.width * 0.12))
                        .position(x: size.width / 2, y: size.height * (0.985 - Self.bodyShare / 2))
                        // The ink lines and the light on the glass stay visible through the milk.
                        .blendMode(.multiply)
                }
            }
            .compositingGroup()
            .accessibilityHidden(true)
    }
}
