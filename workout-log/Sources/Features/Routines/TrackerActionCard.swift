import SwiftUI

/// A raised card on the Tracker: a 3D icon, a title and a line under it ("New routine", "Start empty
/// workout").
struct TrackerActionCard: View {
    let title: String
    let detail: String
    /// A 3D icon from the asset catalog.
    let art: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Image(art)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.trackerArt, height: Theme.Size.trackerArt)
                    .accessibilityHidden(true)
                Text(title)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Text(detail)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .contentShape(.rect)
        }
        .buttonStyle(RaisedButtonStyle(face: Theme.surface, lip: Theme.hairline))
        .accessibilityLabel(title)
        .accessibilityHint(detail)
    }
}
