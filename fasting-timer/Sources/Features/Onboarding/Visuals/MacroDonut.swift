import SwiftUI

/// A donut of shares that add up to 1, drawn up to `amount`.
struct MacroDonut: View {
    let shares: [Double]
    let colors: [Color]
    var amount: Double = 1

    var body: some View {
        ZStack {
            Circle().stroke(Theme.track, lineWidth: Theme.Stroke.ring)
            ForEach(shares.indices, id: \.self) { index in
                let start = shares.prefix(index).reduce(0, +)
                Circle()
                    .trim(from: start * amount, to: (start + shares[index]) * amount)
                    .stroke(colors[index], style: StrokeStyle(lineWidth: Theme.Stroke.ring, lineCap: .butt))
                    .rotationEffect(.degrees(-90))
            }
        }
        .accessibilityHidden(true)
    }
}
