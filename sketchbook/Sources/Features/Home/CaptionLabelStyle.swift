import SwiftUI

/// A small icon and its words, close together, for the lines under a journal title.
struct CaptionLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: Theme.Spacing.xxs) {
            configuration.icon
                .imageScale(.small)
                .accessibilityHidden(true)
            configuration.title
                .lineLimit(1)
        }
    }
}
