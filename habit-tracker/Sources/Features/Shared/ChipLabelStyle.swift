import SwiftUI

/// Icon and title with a fixed 8 pt gap.
struct ChipLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: Theme.Spacing.xs) {
            configuration.icon
            configuration.title
        }
    }
}
