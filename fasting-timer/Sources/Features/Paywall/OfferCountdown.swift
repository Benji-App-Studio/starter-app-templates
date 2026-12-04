import SwiftUI

/// "Offer ends in 01 : 59 : 51", ticking each second.
struct OfferCountdown: View {
    let deadline: Date
    var compact = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let remaining = max(0, deadline.timeIntervalSince(context.date))
            let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: Theme.Spacing.xxs))
                : AnyLayout(HStackLayout(spacing: Theme.Spacing.xs))
            layout {
                if !compact {
                    Text("Offer ends in").font(Theme.Typeface.callout).foregroundStyle(Theme.muted)
                }
                Text(Self.format(remaining))
                    .font((compact ? Theme.Typeface.headline : Theme.Typeface.stat).monospacedDigit())
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .contentTransition(.numericText(countsDown: true))
                    .animation(Motion.tick, value: Int(remaining))
            }
            .accessibilityElement(children: .combine)
        }
    }

    static func format(_ interval: TimeInterval) -> String {
        let total = Int(interval)
        let pad = { (value: Int) in value < 10 ? "0\(value)" : "\(value)" }
        return "\(pad(total / 3600)) : \(pad((total % 3600) / 60)) : \(pad(total % 60))"
    }
}
