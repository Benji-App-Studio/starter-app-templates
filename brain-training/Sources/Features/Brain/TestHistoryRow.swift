import SwiftUI

/// One completed self-check: title, band, score, when.
struct TestHistoryRow: View {
    let result: TestResult

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            if let test = result.test {
                Image(systemName: test.symbol)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                    .dynamicTypeSize(...Theme.denseTypeLimit)
                    .background(test.category.tileGradient, in: .rect(cornerRadius: Theme.Radius.small))
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(result.test?.title ?? "Self-check")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                Text("\(result.test?.band(for: result.score).title ?? ""), \(result.takenAt.formatted(.relative(presentation: .named)))")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            Spacer(minLength: Theme.Spacing.xs)
            Text("\(result.score)/\(result.maxScore)")
                .font(Theme.Typeface.headline)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
        }
        .padding(Theme.Spacing.sm)
        .accessibilityElement(children: .combine)
    }
}
