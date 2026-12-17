import SwiftData
import SwiftUI

/// The Tests tab: the self-check picked from the onboarding answers first, then every check.
struct TestsView: View {
    @Environment(AppModel.self) private var model
    @Query(sort: \TestResult.takenAt, order: .reverse) private var results: [TestResult]
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Text beside Pip normally; stacked at accessibility sizes so the badge and title keep whole words.
    private var recommendedLayout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.md))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.md))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text("\(Text("Self").foregroundStyle(Theme.accent))-checks")
                            .font(Theme.Typeface.display)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text("Short questionnaires about how your mind feels lately. For reflection, not diagnosis.")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    recommended
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        SectionHeader(title: "All self-checks")
                        ForEach(TestLibrary.all) { test in
                            NavigationLink(value: test.id) {
                                TestRow(test: test, isLocked: !model.canTake(test), lastResult: last(test))
                            }
                            .buttonStyle(PressStyle())
                            .accessibilityIdentifier("test-\(test.id)")
                        }
                    }
                }
                .padding(Theme.Spacing.gutter)
            }
            .pageBackground()
            .statusBarScrim()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: String.self) { id in
                if let test = TestLibrary.test(id) {
                    TestDetailView(test: test)
                }
            }
        }
    }

    private func last(_ test: SelfTest) -> TestResult? {
        results.first { $0.testID == test.id }
    }

    private var recommended: some View {
        let test = model.recommendedTest
        return NavigationLink(value: test.id) {
            recommendedLayout {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("Recommended for you")
                        .font(Theme.Typeface.badge)
                        .foregroundStyle(Theme.onAccent)
                        .padding(.horizontal, Theme.Spacing.xs)
                        .padding(.vertical, Theme.Spacing.xxs)
                        .background(Theme.accent, in: .capsule)
                        .dynamicTypeSize(...Theme.denseTypeLimit)
                    Text(test.title)
                        .font(Theme.Typeface.title2)
                        .foregroundStyle(Theme.ink)
                    Text("\(test.questions.count) questions, \(test.minutes) min")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                if !typeSize.isAccessibilitySize {
                    Spacer(minLength: 0)
                }
                Mascot(pose: .clipboard, size: Theme.Size.smallArt)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .card(padding: Theme.Spacing.lg)
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
        .accessibilityIdentifier("test-recommended")
    }
}
