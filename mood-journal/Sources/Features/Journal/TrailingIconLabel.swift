import SwiftUI

/// A label with its icon after the text, for pill buttons like "Today, 10:40 ⌄".
struct TrailingIconLabel: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: Theme.Spacing.xxs) {
            configuration.title
            configuration.icon.imageScale(.small)
        }
    }
}
