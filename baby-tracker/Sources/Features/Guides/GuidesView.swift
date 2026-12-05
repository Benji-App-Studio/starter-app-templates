import SwiftUI

/// Bundled articles with All / Feeding / Sleep / You tabs and illustrated cards.
struct GuidesView: View {
    @State private var category: GuideCategory?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var guides: [Guide] {
        guard let category else { return GuidesConfig.all }
        return GuidesConfig.all.filter { $0.category == category }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    SegmentedPicker(options: [(GuideCategory?.none, "All")] + GuideCategory.allCases.map { (Optional($0), $0.title) },
                                    selection: $category)
                    ForEach(guides) { guide in
                        NavigationLink(value: guide) { GuideCard(guide: guide) }
                            .buttonStyle(PressStyle())
                            .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                    }
                }
                .padding(Theme.Spacing.gutter)
                .animation(Motion.step, value: category)
            }
            .background(Theme.background)
            .navigationTitle("Guides")
            .navigationDestination(for: Guide.self) { GuideArticleView(guide: $0) }
        }
    }
}
