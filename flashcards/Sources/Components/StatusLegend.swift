import SwiftUI

/// The three groups of the status bar with their counts. They wrap to lines of their own at large text.
struct StatusLegend: View {
    let counts: [LearningStatus: Int]
    let algorithm: Algorithm

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Theme.Spacing.md) { items }
            VStack(alignment: .leading, spacing: 2) { items }
        }
        .font(Theme.Typeface.caption)
        .foregroundStyle(Theme.secondary)
        .accessibilityElement(children: .combine)
    }

    private var items: some View {
        ForEach(LearningStatus.allCases) { status in
            HStack(spacing: 5) {
                Circle().fill(status.color).frame(width: 8, height: 8)
                Text("\(status.title(for: algorithm)) \(counts[status] ?? 0)")
                    .lineLimit(1)
            }
        }
    }
}
