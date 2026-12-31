import SwiftUI

/// Covers a line of words before it comes and hides it when it has gone. Does nothing while the whole
/// page turns, because then the words travel with the page.
struct WordCover: ViewModifier {
    let isComing: Bool
    let isGone: Bool

    @Environment(\.turnsPage) private var turnsPage
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let isCovered = isComing && !turnsPage
        content
            .mask(alignment: .leading) {
                Rectangle()
                    .scaleEffect(x: isCovered && !reduceMotion ? 0 : 1, anchor: .leading)
                    .padding(-Theme.Spacing.xs)
            }
            .animation(Motion.wordsIn, value: isCovered)
            .opacity((isGone && !turnsPage) || (isCovered && reduceMotion) ? 0 : 1)
            .animation(isGone ? Motion.wordsOut : Motion.wordsIn, value: isGone || isCovered)
    }
}
