import SwiftUI

/// The words and the buttons of a sheet of paper. It is as high as its words. When they do not fit,
/// they scroll and the buttons stay.
struct PanelLayout<Words: View, Buttons: View>: View {
    var spacing: CGFloat = Theme.Spacing.lg
    @ViewBuilder let words: Words
    @ViewBuilder let buttons: Buttons

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            ViewThatFits(in: .vertical) {
                content
                ScrollView { content }.scrollIndicators(.hidden)
            }
            VStack(spacing: Theme.Spacing.xxs) { buttons }
                .padding(.horizontal, Theme.Spacing.gutter)
        }
        .padding(.bottom, Theme.Spacing.xs)
    }

    private var content: some View {
        VStack(spacing: spacing) { words }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xl)
    }
}
