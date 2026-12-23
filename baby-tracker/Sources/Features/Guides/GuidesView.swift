import SwiftUI

/// Bundled articles under a large serif title, with All / Feeding / Sleep / You text filters.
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
                VStack(alignment: .leading, spacing: 0) {
                    Text("Guides")
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    GuideFilterBar(selection: $category)
                        .padding(.bottom, Theme.Spacing.md)
                    LazyVStack(alignment: .leading, spacing: Theme.Spacing.section + Theme.Spacing.xs) {
                        ForEach(guides) { guide in
                            NavigationLink(value: guide) { GuideCard(guide: guide) }
                                .buttonStyle(PressStyle())
                                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                        }
                    }
                }
                .frame(maxWidth: 640, alignment: .leading)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.section)
                .animation(Motion.step, value: category)
            }
            .background(Theme.background)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .navigationTitle("Guides")
            .navigationDestination(for: Guide.self) { GuideArticleView(guide: $0) }
        }
    }
}
