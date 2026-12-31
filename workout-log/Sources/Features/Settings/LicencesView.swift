import SwiftUI

/// Settings › About › Licences: work by other people in the app, with the notices they ask for.
struct LicencesView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text(LicenceNotices.bodyFigures.title)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(LicenceNotices.bodyFigures.text)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .textSelection(.enabled)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Theme.Spacing.gutter)
        }
        .background(Theme.background)
        .navigationTitle("Licences")
        .navigationBarTitleDisplayMode(.inline)
    }
}
