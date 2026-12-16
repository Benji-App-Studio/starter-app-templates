import SwiftUI

/// Search results as rows, or the "Find your next test" empty state with popular keywords.
struct TestSearchResults: View {
    @Environment(AppModel.self) private var model
    let query: String
    let completed: Set<String>
    let open: (TestDefinition) -> Void

    var body: some View {
        let needle = query.trimmingCharacters(in: .whitespaces).lowercased()
        let results = needle.isEmpty ? [] : TestCatalog.all.filter { test in
            ([test.title, test.summary] + test.tags).contains { $0.lowercased().contains(needle) }
        }
        VStack(spacing: Theme.Spacing.sm) {
            if results.isEmpty {
                EmptyStateView(image: "pip-search", title: "Find Your Next Test", message: TestCatalog.searchKeywords)
            }
            ForEach(results) { test in
                Button { open(test) } label: {
                    HStack(spacing: Theme.Spacing.sm) {
                        Image(test.cover)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 64, height: 64)
                            .clipShape(.rect(cornerRadius: Theme.Radius.small))
                        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                            Text(test.title)
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.ink)
                            HStack(spacing: Theme.Spacing.xxs) {
                                TagPill(text: "\(test.minutes) min")
                                TagPill(text: "\(test.questions.count) questions")
                            }
                        }
                        Spacer()
                        Image(systemName: completed.contains(test.id) ? "checkmark.circle.fill"
                              : model.canTake(test) ? "chevron.right" : "lock.fill")
                            .foregroundStyle(completed.contains(test.id) ? Theme.success : Theme.secondary)
                    }
                    .card(padding: Theme.Spacing.sm)
                }
                .buttonStyle(PressStyle())
            }
        }
    }
}
