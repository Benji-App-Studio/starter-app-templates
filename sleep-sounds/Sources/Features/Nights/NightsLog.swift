import SwiftUI

/// Every night, newest first, separated by hairlines.
struct NightsLog: View {
    let sessions: [NightSession]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Every night")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(sessions) { session in
                    NightRow(session: session)
                    Divider().overlay(Theme.hairline)
                }
            }
            Text("Hold a night to remove it.")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .padding(.top, Theme.Spacing.xs)
        }
    }
}
