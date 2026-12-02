import SwiftUI

struct RestartUndoMessage: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text("Counter restarted")
                .font(Theme.Typeface.labelStrong)
                .foregroundStyle(Theme.ink)
            Text("The last run is in History.")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}
