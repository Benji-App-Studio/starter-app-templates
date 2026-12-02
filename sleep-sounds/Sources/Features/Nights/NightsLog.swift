import SwiftUI

/// Every night, newest first, separated by hairlines, each with a bar against the longest one.
struct NightsLog: View {
    let sessions: [NightSession]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Every night")
                .font(Theme.Typeface.section)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            LazyVStack(alignment: .leading, spacing: 0) {
                let longest = sessions.map(\.duration).max() ?? 0
                ForEach(sessions) { session in
                    NightRow(session: session, longest: longest)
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
