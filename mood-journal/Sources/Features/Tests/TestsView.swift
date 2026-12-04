import SwiftData
import SwiftUI

/// Tests: search, today's featured test, your picks from onboarding, the shelves, and a bar to
/// continue a test in progress.
struct TestsView: View {
    @Environment(AppModel.self) private var model
    @Query(sort: \TestRecord.startedAt, order: .reverse) private var records: [TestRecord]
    @State private var path: [String] = []
    @State private var query = ""

    var body: some View {
        let completed = Set(records.filter(\.isComplete).map(\.testID))
        let inProgress = records.first { !$0.isComplete && $0.answeredCount > 0 }
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                    if query.isEmpty {
                        FeaturedCard(test: TestCatalog.featured()) { path.append($0.id) }
                            .padding(.horizontal, Theme.Spacing.gutter)
                        if !model.likedTests.isEmpty {
                            TestShelf(title: "Your Picks", tests: TestCatalog.tests(model.likedTests),
                                      completed: completed, showsCount: false, open: open)
                        }
                        TestShelf(title: "Most Popular", tests: TestCatalog.tests(TestCatalog.mostPopular),
                                  completed: completed, showsCount: false, open: open)
                        TestShelf(title: "Explore Yourself", tests: TestCatalog.tests(TestCatalog.explore),
                                  completed: completed, showsCount: false, open: open)
                        TestShelf(title: "Uplifting Quizzes", tests: TestCatalog.quizzes,
                                  completed: completed, showsCount: false, open: open)
                    } else {
                        TestSearchResults(query: query, completed: completed, open: open)
                            .padding(.horizontal, Theme.Spacing.gutter)
                    }
                }
                .padding(.vertical, Theme.Spacing.md)
            }
            .paperBackground()
            .navigationTitle("Tests")
            .searchable(text: $query, prompt: "Search tests")
            .safeAreaInset(edge: .bottom) {
                if let inProgress, let test = TestCatalog.test(inProgress.testID), query.isEmpty {
                    continueBar(test: test, record: inProgress)
                }
            }
            .navigationDestination(for: String.self) { id in
                if let test = TestCatalog.test(id) { TestDetailView(test: test) }
            }
        }
        .onAppear(perform: openRequested)
        .onChange(of: model.openTest) { openRequested() }
    }

    private func open(_ test: TestDefinition) {
        path.append(test.id)
    }

    private func openRequested() {
        guard let id = model.openTest else { return }
        model.openTest = nil
        path = [id]
    }

    private func continueBar(test: TestDefinition, record: TestRecord) -> some View {
        Button { path.append(test.id) } label: {
            HStack(spacing: Theme.Spacing.sm) {
                Image(test.cover)
                    .resizable()
                    .scaledToFill()
                    .frame(width: Theme.Size.icon, height: Theme.Size.icon)
                    .clipShape(.rect(cornerRadius: Theme.Radius.small / 1.5))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Continue")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.onPlum.opacity(0.8))
                    Text(test.title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.onPlum)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                Spacer()
                Text("\(record.answeredCount)/\(test.questions.count)")
                    .font(Theme.Typeface.captionBold)
                    .foregroundStyle(Theme.onPlum)
                    .monospacedDigit()
                Image(systemName: "chevron.right")
                    .foregroundStyle(Theme.onPlum)
            }
            .padding(Theme.Spacing.sm)
            .dynamicTypeSize(...Theme.Size.fixedControlType)
            .background(Theme.plum, in: .rect(cornerRadius: Theme.Radius.control))
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xs)
        }
        .buttonStyle(PressStyle())
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}
