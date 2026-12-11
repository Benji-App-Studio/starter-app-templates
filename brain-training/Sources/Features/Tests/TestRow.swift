import SwiftUI

/// A self-check in the list: symbol, title, length, last score, lock.
struct TestRow: View {
    let test: SelfTest
    let isLocked: Bool
    let lastResult: TestResult?

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: test.symbol)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: Theme.Size.thumb, height: Theme.Size.thumb)
                .background(test.category.tileGradient, in: .rect(cornerRadius: Theme.Radius.row))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(test.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(test.summary)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
                Text(caption)
                    .font(Theme.Typeface.small.weight(.semibold))
                    .foregroundStyle(lastResult == nil ? Theme.muted : test.category.color)
            }
            Spacer(minLength: 0)
            Image(systemName: isLocked ? "lock.fill" : "chevron.right")
                .font(.footnote.weight(.bold))
                .foregroundStyle(Theme.muted)
                .accessibilityHidden(true)
        }
        .card(padding: Theme.Spacing.sm)
        .contentShape(.rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
        .accessibilityValue(isLocked ? "Locked" : "")
    }

    private var caption: String {
        if let lastResult {
            return "Last: \(lastResult.score) of \(lastResult.maxScore) · \(lastResult.takenAt.formatted(.relative(presentation: .named)))"
        }
        return "\(test.questions.count) questions · \(test.minutes) min"
    }
}
