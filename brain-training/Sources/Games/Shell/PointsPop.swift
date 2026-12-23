import SwiftUI

/// "+30" that rises a little and fades after a right answer. With Reduce Motion it only fades.
struct PointsPop: View {
    let points: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var gone = false

    var body: some View {
        Text("+\(points)")
            .font(Theme.Typeface.headline)
            .monospacedDigit()
            .foregroundStyle(Theme.successFill)
            .padding(.horizontal, Theme.Spacing.xs)
            .background(Theme.successSoft, in: .capsule)
            .offset(y: gone && !reduceMotion ? -Motion.pop : 0)
            .opacity(gone ? 0 : 1)
            .onAppear { gone = true }
            .animation(.smooth(duration: 0.6).delay(0.15), value: gone)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
