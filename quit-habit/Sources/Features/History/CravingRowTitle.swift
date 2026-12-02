import SwiftUI

/// What set the craving off, and when.
struct CravingRowTitle: View {
    let craving: Craving

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(CravingTrigger.label(for: craving.trigger) ?? "Craving")
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.ink)
            Text(craving.createdAt, format: .dateTime.month(.abbreviated).day().hour().minute())
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
        }
    }
}
