import SwiftUI

/// Opens an article, or the paywall when it's a Premium one.
struct ArticleLink<Label: View>: View {
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    let article: Article
    let section: ExploreSection
    @ViewBuilder let label: Label

    var body: some View {
        if model.entitled || section.isFree(article) {
            NavigationLink(value: article) { label }
                .buttonStyle(PressStyle())
        } else {
            Button { router.open(.paywall) } label: { label }
                .buttonStyle(PressStyle())
                .accessibilityHint("Premium")
        }
    }
}
