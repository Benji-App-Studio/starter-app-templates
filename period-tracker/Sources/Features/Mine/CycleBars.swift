import SwiftUI

/// The last few cycle lengths as horizontal bars against the longest.
struct CycleBars: View {
    let lengths: [Int]
    let average: Int

    var body: some View {
        let longest = CGFloat(max(lengths.max() ?? 1, 1))
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            ForEach(Array(lengths.enumerated().reversed()), id: \.offset) { _, length in
                HStack(spacing: Theme.Spacing.xs) {
                    GeometryReader { proxy in
                        Capsule()
                            .fill(abs(length - average) > 3 ? Theme.violet : Theme.accent)
                            .frame(width: proxy.size.width * CGFloat(length) / longest)
                    }
                    .frame(height: 10)
                    Text("\(length) d")
                        .font(Theme.Typeface.small.monospacedDigit())
                        .foregroundStyle(Theme.muted)
                        .fixedSize()
                        .frame(minWidth: 40, alignment: .trailing)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Recent cycles: " + lengths.reversed().map { "\($0) days" }.joined(separator: ", "))
    }
}
