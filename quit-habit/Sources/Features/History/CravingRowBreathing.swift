import SwiftUI

/// How long the person breathed through it, when they did.
struct CravingRowBreathing: View {
    let seconds: Int

    var body: some View {
        if seconds > 0 {
            Text("\(max(1, Int((Double(seconds) / DurationParts.minute).rounded()))) min breathing")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.accentInk)
                .monospacedDigit()
                .lineLimit(1)
        }
    }
}
