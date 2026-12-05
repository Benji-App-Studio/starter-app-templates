import SwiftUI

/// A collection: its hero, what it covers and its articles.
struct ArticleListView: View {
    let collection: ArticleCollection

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                DetailHero(title: collection.title, pill: "\(collection.articles.count) articles", art: collection.art, tint: collection.tint)
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    AboutBlock(text: collection.about)
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text("Articles list").font(Theme.Typeface.title3).foregroundStyle(Theme.ink)
                        ForEach(collection.articles) { article in
                            NavigationLink(value: article) {
                                ArticleRow(article: article)
                            }
                            .buttonStyle(PressStyle())
                        }
                    }
                }
                .padding(Theme.Spacing.gutter)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.background, in: .rect(topLeadingRadius: Theme.Radius.card, topTrailingRadius: Theme.Radius.card))
                .offset(y: -Theme.Radius.card)
            }
        }
        .scrollIndicators(.hidden)
        .background {
            VStack(spacing: 0) {
                collection.tint.color
                Theme.background
            }
            .ignoresSafeArea()
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
    }
}
