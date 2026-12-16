import SwiftUI

/// Title first, icon after it: "Show XP breakdown ⌄".
struct TrailingIconLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: Theme.Spacing.xxs) {
            configuration.title
            configuration.icon
        }
    }
}
