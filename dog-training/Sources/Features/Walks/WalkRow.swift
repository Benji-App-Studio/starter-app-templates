import SwiftUI

/// A walk in the list: its name, when, how long and how far.
struct WalkRow: View {
    let walk: Walk
    let kilometres: Bool

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: walk.route.isEmpty ? "figure.walk" : "map")
                .foregroundStyle(Theme.mint)
                .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                .background(Theme.mintSoft, in: .circle)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(walk.name)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(walk.startedAt.formatted(.dateTime.weekday(.abbreviated).day().month().hour().minute()))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: Theme.Spacing.xxs) {
                Text(WalkFormat.distance(walk.meters, kilometres: kilometres))
                    .font(Theme.Typeface.headline.monospacedDigit())
                    .foregroundStyle(Theme.ink)
                Text(WalkFormat.duration(walk.seconds))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
        }
        .padding(Theme.Spacing.sm)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
        .contentShape(.rect(cornerRadius: Theme.Radius.row))
        .accessibilityElement(children: .combine)
    }
}
