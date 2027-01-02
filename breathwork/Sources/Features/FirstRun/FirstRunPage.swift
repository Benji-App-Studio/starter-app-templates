import SwiftUI

/// A page of the first run: a question, a sentence, and the answers under it.
struct FirstRunPage<Content: View>: View {
    let title: String
    let text: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            VStack(spacing: Theme.Spacing.xs) {
                Text(title).font(Theme.Typeface.display).accessibilityAddTraits(.isHeader)
                Text(text).font(Theme.Typeface.body).foregroundStyle(Theme.secondary)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, Theme.Spacing.xs)
            .unfolds(0)
            content
        }
    }
}
