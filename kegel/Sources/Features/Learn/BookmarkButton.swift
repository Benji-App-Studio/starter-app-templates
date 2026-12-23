import SwiftUI

/// Save or unsave an article. Kept on this phone with the rest of the app's state.
struct BookmarkButton: View {
    let articleID: String
    var onDark = false

    @Environment(AppModel.self) private var model

    var body: some View {
        let isSaved = model.savedArticles.contains(articleID)
        Button { model.toggleSaved(articleID) } label: {
            Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(isSaved ? Theme.accent : (onDark ? Theme.onStage : Theme.ink))
                .frame(width: Theme.Size.iconWell - Theme.Spacing.xxs, height: Theme.Size.iconWell - Theme.Spacing.xxs)
                .background(.ultraThinMaterial, in: .circle)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
                .contentTransition(.symbolEffect(.replace))
        }
        .buttonStyle(PressStyle())
        .sensoryFeedback(.selection, trigger: isSaved)
        .accessibilityLabel(isSaved ? "Remove from saved" : "Save article")
    }
}
