import SwiftUI

/// The bar that holds a page's main button at its foot.
struct SceneFootBar<Content: View>: View {
    var fill: Color = Theme.background
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) { content }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .padding(.bottom, Theme.Spacing.xs)
            .frame(maxWidth: .infinity)
            .background(fill)
            .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
