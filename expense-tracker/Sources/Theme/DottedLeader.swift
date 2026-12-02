import SwiftUI

/// The dotted leader of a printed statement, running from a label to its amount.
struct DottedLeader: View {
    var body: some View {
        DottedLine()
            .stroke(Theme.muted, style: Theme.Stroke.dotted)
            .frame(height: Theme.Spacing.hairline)
            .frame(minWidth: Theme.Spacing.md)
            .accessibilityHidden(true)
    }
}
