import SwiftUI

/// 3, 2, 1 before play.
struct CountdownView: View {
    let value: Int

    var body: some View {
        Text(value, format: .number)
            .font(.system(size: 120, weight: .heavy, design: .rounded))
            .monospacedDigit()
            .foregroundStyle(Theme.accent)
            .contentTransition(.numericText(countsDown: true))
            .motion(Motion.tick, value: value)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .accessibilityLabel("Starting in \(value)")
    }
}
