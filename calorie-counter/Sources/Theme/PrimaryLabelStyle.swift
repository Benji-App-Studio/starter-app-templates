import SwiftUI

/// Title alone, or a symbol and title side by side.
struct PrimaryLabelStyle: LabelStyle {
    let showsIcon: Bool

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: Theme.Spacing.xs) {
            if showsIcon { configuration.icon }
            configuration.title
        }
    }
}
