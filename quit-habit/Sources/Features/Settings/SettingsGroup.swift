import SwiftUI

/// A heading and its rows, flat on the page and divided by hairlines: no grouped cards, so Settings
/// reads like the rest of the app instead of like the system's own Settings.
struct SettingsGroup<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            SettingsHeading(title: title)
            VStack(spacing: 0) {
                content
            }
        }
    }
}
