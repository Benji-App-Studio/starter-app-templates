import SwiftUI

/// A row of choice chips that stacks them instead when their labels would not fit side by side,
/// so no label is ever cut short at large text sizes.
struct ChipRow<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Theme.Spacing.xs) { content }
            VStack(spacing: Theme.Spacing.xs) { content }
        }
    }
}
