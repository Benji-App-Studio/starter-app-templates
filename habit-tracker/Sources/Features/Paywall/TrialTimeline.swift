import SwiftUI

/// The trial as three dots on a line: today, the reminder day, the billing day.
struct TrialTimeline: View {
    let days: Int
    let price: String
    let period: String

    var body: some View {
        let midway = max(2, days - 2)
        let points = [
            (title: "Today", body: "Full access, free"),
            (title: "Day \(midway)", body: "Cancel anytime"),
            (title: "Day \(days)", body: "\(price) a \(period)"),
        ]

        HStack(alignment: .top, spacing: 0) {
            ForEach(points.indices, id: \.self) { index in
                VStack(spacing: Theme.Spacing.xs) {
                    Circle()
                        .fill(index == 0 ? Theme.accent : Theme.background)
                        .strokeBorder(Theme.accent, lineWidth: Theme.Line.timeline)
                        .frame(width: Theme.Size.timelineDot, height: Theme.Size.timelineDot)
                        .frame(maxWidth: .infinity)
                        .background {
                            // Each column draws its half of the line on either side of its dot.
                            HStack(spacing: 0) {
                                Rectangle().fill(index == 0 ? .clear : Theme.track)
                                Rectangle().fill(index == points.count - 1 ? .clear : Theme.track)
                            }
                            .frame(height: Theme.Line.timeline)
                        }
                    VStack(spacing: Theme.Spacing.xxs) {
                        Text(points[index].title)
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.ink)
                        Text(points[index].body)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Theme.Spacing.xxs)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}
