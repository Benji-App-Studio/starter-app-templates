import SwiftUI

/// A heading in the journal's serif with its ruled lines under it.
struct SettingsGroup<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            SectionLabel(title: title)
            VStack(alignment: .leading, spacing: 0) {
                content
            }
        }
    }
}
