import SwiftUI

/// A titled carousel of tests with an "n/m completed" count. Tapping a card opens it through
/// `AppModel.open`, which shows the paywall for locked tests.
struct TestShelf: View {
    @Environment(AppModel.self) private var model
    let title: String
    var symbol: String?
    var color: Color = Theme.ink
    var style: TestCard.Style = .standard
    let tests: [TestDefinition]
    let completed: Set<String>
    var showsCount = true
    var showsSummary = true
    let open: (TestDefinition) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: title, symbol: symbol, color: color) {
                if showsCount {
                    Text("\(tests.filter { completed.contains($0.id) }.count)/\(tests.count) completed")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(color == Theme.ink ? Theme.secondary : color.opacity(0.85))
                        .monospacedDigit()
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            ScrollView(.horizontal) {
                HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                    ForEach(tests) { test in
                        Button { open(test) } label: {
                            TestCard(test: test, isDone: completed.contains(test.id),
                                     isLocked: !model.canTake(test), showsSummary: showsSummary, style: style)
                        }
                        .buttonStyle(PressStyle())
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.xxs)
            }
            .scrollIndicators(.hidden)
        }
    }
}
