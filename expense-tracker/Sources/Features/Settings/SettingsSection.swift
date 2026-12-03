import SwiftUI

/// A captioned group of Settings rows.
struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            CaptionText(title)
                .padding(.bottom, Theme.Spacing.xxs)
            content
        }
    }
}
