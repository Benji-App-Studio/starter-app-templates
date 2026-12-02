import SwiftUI

/// What sits on the dial's cap: a large Unbounded number and a short caption. The number is set
/// big and scaled down to fit the cap, so it fills any dial size without touching the wedge.
struct DialReading: View {
    let number: String
    var caption: String?
    /// Keeps the digits rolling instead of crossfading when the number changes.
    var numericValue: Double?
    var dimmed = false

    var body: some View {
        VStack(spacing: 0) {
            Text(number)
                .font(Theme.Typeface.numeralHero)
                .tracking(Theme.Typeface.numeralTracking)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(Theme.Typeface.capFit)
                .foregroundStyle(Theme.ink)
                .opacity(dimmed ? Theme.Opacity.dimmed : 1)
                .numericTransition(numericValue ?? 0)
            if let caption {
                Text(caption)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Typeface.captionFit)
            }
        }
        .multilineTextAlignment(.center)
    }
}
