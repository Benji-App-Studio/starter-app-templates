import SwiftUI

/// "0%", "50%", "100%" beside the week bars, each on its grid line.
struct AxisLabels: View {
    let plotHeight: CGFloat
    let width: CGFloat

    var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach([0.0, 0.5, 1.0], id: \.self) { tick in
                Text(tick, format: .percent.precision(.fractionLength(0)))
                    .font(Theme.Typeface.axis)
                    .foregroundStyle(Theme.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .position(x: width / 2, y: plotHeight * (1 - tick))
            }
        }
        .accessibilityHidden(true)
    }
}
