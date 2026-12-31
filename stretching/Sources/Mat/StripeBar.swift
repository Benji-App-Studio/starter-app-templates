import SwiftUI

/// A narrow mat on the loom, woven from left to right: your class while it runs, or your answers in
/// the first questions.
struct StripeBar: View {
    let stripes: [MatStripe]
    /// 0...1
    let value: Double
    var track: Color = Theme.Player.ink.opacity(0.14)
    var label = "Class progress"
    var animation = Motion.second
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 3).fill(track)
            WovenMat(stripes: stripes, woven: value, fringe: 0)
                .clipShape(.rect(cornerRadius: 3))
                .animation(Motion.animation(animation, reduceMotion: reduceMotion), value: value)
        }
        .frame(height: 12)
        .accessibilityElement()
        .accessibilityLabel(label)
        .accessibilityValue("\(Int((value * 100).rounded())) percent")
    }
}
