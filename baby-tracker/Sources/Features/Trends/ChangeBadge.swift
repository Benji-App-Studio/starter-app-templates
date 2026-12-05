import SwiftUI

/// "▲ 12%" against the previous period. Neutral colors: more sleep or more feeds isn't good or bad by itself.
struct ChangeBadge: View {
    let current: Double?
    let previous: Double?

    var body: some View {
        if let current, let previous, previous > 0 {
            let change = (current - previous) / previous * 100
            let rounded = Int(change.rounded())
            HStack(spacing: 2) {
                Image(systemName: rounded == 0 ? "equal" : (rounded > 0 ? "arrow.up" : "arrow.down"))
                Text(rounded == 0 ? "Same" : "\(abs(rounded))%")
            }
            .font(Theme.Typeface.micro.weight(.semibold))
            .foregroundStyle(Theme.secondary)
            .padding(.horizontal, Theme.Spacing.xs)
            .padding(.vertical, 3)
            .background(Theme.raised, in: .capsule)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(rounded == 0 ? "Same as the previous period" : "\(rounded > 0 ? "Up" : "Down") \(abs(rounded)) percent from the previous period")
        }
    }
}
