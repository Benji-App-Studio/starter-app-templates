import SwiftUI

/// Title first, icon after: "Enter Course 2 ▶".
struct TrailingIconLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: Theme.Spacing.xs) {
            configuration.title
            configuration.icon
        }
    }
}
