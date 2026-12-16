import SwiftUI

/// Steps by part of the day.
struct ActiveTimesCard: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let parts: [DayPart: Int]

    var body: some View {
        let total = max(1, parts.values.reduce(0, +))
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Active times")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            ForEach(DayPart.allCases) { part in
                let share = Double(parts[part] ?? 0) / Double(total)
                let label = Label(part.title, systemImage: part.symbol)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                let percent = Text(share.formatted(.percent.precision(.fractionLength(0))))
                    .font(Theme.Typeface.caption.monospacedDigit())
                    .foregroundStyle(Theme.secondary)
                Group {
                    if typeSize.isAccessibilitySize {
                        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                            HStack { label; Spacer(); percent }
                            Meter(value: share, tint: Theme.accent, height: Theme.Size.meter)
                        }
                    } else {
                        HStack(spacing: Theme.Spacing.sm) {
                            label.frame(width: Theme.Size.labelColumn + Theme.Size.glyphColumn, alignment: .leading)
                            Meter(value: share, tint: Theme.accent, height: Theme.Size.meter)
                            percent.frame(width: Theme.Size.valueColumn, alignment: .trailing)
                        }
                    }
                }
                .accessibilityElement(children: .combine)
            }
            if let top = parts.max(by: { $0.value < $1.value }), top.value > 0 {
                let share = Double(top.value) / Double(total)
                Text("You're most active \(top.key.phrase), with \(share.formatted(.percent.precision(.fractionLength(0)))) of your steps.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .card()
    }
}
