import SwiftUI

/// One bar split into not studied, learning and mastered.
struct StatusBar: View {
    let counts: [LearningStatus: Int]

    private var total: Int { counts.values.reduce(0, +) }

    var body: some View {
        GeometryReader { proxy in
            HStack(spacing: 2) {
                ForEach(LearningStatus.allCases) { status in
                    let count = counts[status] ?? 0
                    if count > 0 {
                        Capsule()
                            .fill(status.color)
                            .frame(width: max(4, proxy.size.width * CGFloat(count) / CGFloat(max(total, 1)) - 2))
                    }
                }
            }
        }
        .frame(height: 8)
        .background(Theme.hairline, in: .capsule)
        .clipShape(.capsule)
        .accessibilityHidden(true)
    }
}
