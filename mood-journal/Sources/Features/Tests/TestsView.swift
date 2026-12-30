import SwiftData
import SwiftUI

/// Tests: a search pill over today's featured hero, the shelves (Most Popular, Uplifting Quizzes,
/// your picks, Explore Yourself), and a bar to continue a test in progress. Tapping the pill opens
/// search: a field with Cancel, then results or the "Find Your Next Test" empty state.
struct TestsView: View {
    @Environment(AppModel.self) private var model
    @Query(sort: \TestRecord.startedAt, order: .reverse) private var records: [TestRecord]
    @State private var path: [TestRoute] = []
    @Namespace private var space
    @State private var query = ""
    @State private var searching = false
    @FocusState private var searchFocused: Bool

    var body: some View {
        let completed = Set(records.filter(\.isComplete).map(\.testID))
        let inProgress = records.first { !$0.isComplete && $0.answeredCount > 0 }
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                    if searching {
                        TestSearchResults(query: query, completed: completed) { open($0, nil) }
                            .padding(.horizontal, Theme.Spacing.gutter)
                            .padding(.top, Theme.Spacing.md)
                    } else {
                        FeaturedCard(test: TestCatalog.featured(on: model.today)) { open($0, nil) }
                        TestShelf(title: "Most Popular", symbol: "star.fill", color: Theme.accent,
                                  tests: TestCatalog.tests(TestCatalog.mostPopular),
                                  completed: completed, showsCount: false, open: open)
                        TestShelf(title: "Uplifting Quizzes", symbol: "sparkles", color: Theme.Tint.roseInk,
                                  tests: TestCatalog.quizzes, completed: completed, showsCount: false, open: open)
                        if !model.likedTests.isEmpty {
                            TestShelf(title: "Your Picks", symbol: "heart.fill", color: Theme.Tint.sageInk,
                                      tests: TestCatalog.tests(model.likedTests),
                                      completed: completed, showsCount: false, open: open)
                        }
                        TestShelf(title: "Explore Yourself", symbol: "safari.fill", color: Theme.plum,
                                  tests: TestCatalog.tests(TestCatalog.explore),
                                  completed: completed, showsCount: false, open: open)
                    }
                }
                .padding(.bottom, Theme.Spacing.md)
            }
            .scrollDismissesKeyboard(.immediately)
            .safeAreaInset(edge: .top) { searchBar }
            .paperBackground()
            .statusBarStrip()
            .toolbarVisibility(.hidden, for: .navigationBar)
            .animation(Motion.quick, value: searching)
            .safeAreaInset(edge: .bottom) {
                if let inProgress, let test = TestCatalog.test(inProgress.testID), !searching {
                    continueBar(test: test, record: inProgress)
                }
            }
            .navigationDestination(for: TestRoute.self) { route in
                if let test = TestCatalog.test(route.id) {
                    TestDetailView(test: test)
                        .zooms(from: route.source, in: space)
                }
            }
        }
        .environment(\.zoomSpace, space)
        .onAppear(perform: openRequested)
        .onChange(of: model.openTest) { openRequested() }
    }

    private func open(_ test: TestDefinition, _ source: String?) {
        path.append(TestRoute(id: test.id, source: source))
    }

    private func openRequested() {
        guard let id = model.openTest else { return }
        model.openTest = nil
        path = [TestRoute(id: id, source: nil)]
    }

    /// A pill over the hero; tapped, it becomes a live field with Cancel.
    private var searchBar: some View {
        HStack(spacing: Theme.Spacing.xs) {
            HStack(spacing: Theme.Spacing.xs) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(Theme.secondary)
                TextField("Search tests", text: $query)
                    .font(Theme.Typeface.callout)
                    .focused($searchFocused)
                    .submitLabel(.search)
                    .disabled(!searching)
                if searching && !query.isEmpty {
                    Button { query = "" } label: {
                        Image(systemName: "xmark.circle.fill").foregroundStyle(Theme.secondary)
                    }
                    .accessibilityLabel("Clear search")
                }
            }
            .padding(.horizontal, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.searchField)
            .background(searching ? AnyShapeStyle(Theme.card) : AnyShapeStyle(.ultraThinMaterial),
                        in: .rect(cornerRadius: Theme.Radius.small))
            .contentShape(.rect)
            .onTapGesture {
                guard !searching else { return }
                searching = true
                Task { searchFocused = true }
            }
            .accessibilityAddTraits(searching ? [] : .isButton)
            if searching {
                Button("Cancel") {
                    query = ""
                    searching = false
                    searchFocused = false
                }
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.plum)
                .frame(minHeight: Theme.Size.tapTarget)
                .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.xxs)
    }

    private func continueBar(test: TestDefinition, record: TestRecord) -> some View {
        Button { open(test, nil) } label: {
            HStack(spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Continue \(test.title)")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.onPlum)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Text("\(Text("\(record.answeredCount)/\(test.questions.count)").bold()) \(Text("Questions").foregroundStyle(Theme.onPlum.opacity(0.6)))")
                        .font(Theme.Typeface.subheadline)
                        .foregroundStyle(Theme.onPlum)
                        .monospacedDigit()
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(.callout, weight: .bold))
                    .foregroundStyle(Theme.onPlum)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .overlay(RoundedRectangle(cornerRadius: Theme.Radius.control - 2).strokeBorder(Theme.onPlum.opacity(0.25), lineWidth: 1.5))
            .dynamicTypeSize(...Theme.Size.fixedControlType)
            .background(Theme.plum, in: .rect(cornerRadius: Theme.Radius.control - 2))
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xs)
        }
        .buttonStyle(PressStyle())
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}
