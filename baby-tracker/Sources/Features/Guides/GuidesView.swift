import SwiftUI

/// Bundled articles with All / Feeding / Sleep / You filters.
struct GuidesView: View {
    @Environment(Navigator.self) private var navigator
    @State private var category: GuideCategory?

    private var guides: [Guide] { GuidesConfig.all.filter { category == nil || $0.category == category } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                GuideFilterBar(selection: $category)
                ForEach(guides) { guide in
                    Button { navigator.path.append(.guide(guide)) } label: { GuideCard(guide: guide) }
                        .buttonStyle(PressStyle())
                }
            }
            .frame(maxWidth: Theme.Size.reading, alignment: .leading)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, Theme.Spacing.gutter)
            .animation(Motion.card, value: category)
        }
        .background(Theme.background)
    }
}
