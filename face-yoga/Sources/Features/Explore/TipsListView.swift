import SwiftUI

/// Every beauty tip.
struct TipsListView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(ArticlesConfig.tips) { article in
                    NavigationLink(value: article) { ArticleRow(article: article) }
                        .buttonStyle(PressStyle())
                }
            }
            .padding(Theme.Spacing.gutter)
        }
        .background(Theme.background)
        .navigationTitle("Beauty Tips")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
    }
}
