import SwiftUI

/// "Reading session done": the book, minutes, pages and leaves earned, how long is left at this
/// pace, and confetti once.
struct SessionSummaryStep: View {
    let outcome: SessionOutcome
    let onNext: () -> Void
    let onSkip: () -> Void
    @Environment(AppModel.self) private var model
    @State private var counted = false

    private var hasMore: Bool { model.usesDetailedWrapUp }

    var body: some View {
        WrapUpScaffold(title: outcome.isFirstSession ? "First reading session done" : "Reading session done") {
            VStack(spacing: Theme.Spacing.sm) {
                BookCover(book: outcome.book, width: Theme.Size.gridCoverWidth * 1.2)
                Text(outcome.book.title)
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.ink)
                Text(outcome.book.author)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
            }
            .multilineTextAlignment(.center)

            HStack(alignment: .top, spacing: Theme.Spacing.xs) {
                MetricColumn(symbol: "clock", value: "\(counted ? outcome.seconds / 60 : 0)",
                             label: outcome.seconds / 60 == 1 ? "Minute" : "Minutes")
                MetricColumn(symbol: "book.pages", value: "\(counted ? outcome.pages : 0)",
                             label: outcome.pages == 1 ? "Page" : "Pages")
                MetricColumn(symbol: "leaf.fill", value: "\(counted ? outcome.leavesEarned : 0)",
                             label: outcome.leavesEarned == 1 ? "Leaf earned" : "Leaves earned", tint: Theme.forest)
            }
            .card(padding: Theme.Spacing.lg)

            if let left = outcome.book.secondsToFinish {
                VStack(spacing: Theme.Spacing.xxs) {
                    Text(ReadingFormat.full(left))
                        .font(Theme.Typeface.stat)
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                    Text("Left to finish book")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
            } else if outcome.book.pagesLeft > 0 {
                Text("\(outcome.book.pagesLeft) pages left to finish the book")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
            }
        } footer: {
            PrimaryButton(title: "Continue", action: onNext)
            if hasMore {
                LinkButton(title: "Skip reading reflection", action: onSkip)
            }
        }
        .overlay { ConfettiView() }
        .sensoryFeedback(.success, trigger: counted) { _, new in new }
        .onAppear {
            withAnimation(Motion.value) { counted = true }
        }
    }
}
