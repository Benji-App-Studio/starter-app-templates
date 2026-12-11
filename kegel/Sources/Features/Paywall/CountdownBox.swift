import SwiftUI

/// One box of the offer countdown: big digits over a unit.
struct CountdownBox: View {
    let value: Int
    let unit: String

    var body: some View {
        VStack(spacing: 0) {
            Text(value, format: .number.precision(.integerLength(2)))
                .font(Theme.Typeface.counter.monospacedDigit())
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText(countsDown: true))
            Text(unit)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        }
        .frame(width: Theme.Size.ring * 0.85, height: Theme.Size.ring * 0.85)
        .background(Theme.surface.opacity(0.9), in: .rect(cornerRadius: Theme.Radius.card))
        .motion(Motion.tick, value: value)
    }
}
