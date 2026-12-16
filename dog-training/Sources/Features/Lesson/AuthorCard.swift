import SwiftUI

/// "Written by the Goodpup team", in place of the reference's named trainer.
struct AuthorCard: View {
    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            ArtTile(pose: .reading, fill: Theme.mintSoft, size: Theme.Size.iconWell + 8)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text("Written by the \(AppConfig.name) team")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text("Reward-based methods only: no punishment, no pain, no fear.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.row))
        .accessibilityElement(children: .combine)
    }
}
