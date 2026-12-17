import SwiftUI

/// One completed self-check: title, band, score, when. At accessibility sizes the score moves
/// under the words so every column keeps whole words.
struct TestHistoryRow: View {
    let result: TestResult

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    symbol
                    details
                    score
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                HStack(spacing: Theme.Spacing.sm) {
                    symbol
                    details
                    Spacer(minLength: Theme.Spacing.xs)
                    score
                }
            }
        }
        .padding(Theme.Spacing.sm)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var symbol: some View {
        if let test = result.test {
            Image(systemName: test.symbol)
                .font(.callout.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                .dynamicTypeSize(...Theme.denseTypeLimit)
                .background(test.category.tileGradient, in: .rect(cornerRadius: Theme.Radius.small))
                .accessibilityHidden(true)
        }
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(result.test?.title ?? "Self-check")
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.ink)
            Text("\(result.test?.band(for: result.score).title ?? ""), \(result.takenAt.formatted(.relative(presentation: .named)))")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        }
    }

    private var score: some View {
        Text("\(result.score)/\(result.maxScore)")
            .font(Theme.Typeface.headline)
            .monospacedDigit()
            .foregroundStyle(Theme.ink)
            .lineLimit(1)
    }
}
