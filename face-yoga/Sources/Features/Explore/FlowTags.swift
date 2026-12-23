import SwiftUI

/// Tags that wrap onto as many lines as they need.
struct FlowTags: View {
    let tags: [String]

    var body: some View {
        WrapLayout(spacing: Theme.Spacing.xs) {
            ForEach(tags, id: \.self) { tag in
                Pill(text: tag, fill: Theme.well, ink: Theme.muted)
            }
        }
    }
}
