import SwiftUI

/// The start time between the minus and plus buttons; a fixed minimum width so the buttons stay put.
struct StartTimeValue: View {
    let time: Date

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .body) private var width: CGFloat = Theme.Size.startTimeValue

    var body: some View {
        Text(FastFormat.time(time))
            .font(Theme.Typeface.body)
            .monospacedDigit()
            .foregroundStyle(Theme.ink)
            .frame(minWidth: width)
            .contentTransition(reduceMotion ? .opacity : .numericText())
            .animation(Motion.quick, value: time)
    }
}
