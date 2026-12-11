import SwiftUI

struct SessionRow: View {
    let session: WorkoutSession

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            PartnerArt(partner: Partner(rawValue: session.partner) ?? .juno, pose: "cheer")
                .frame(width: 48, height: 48)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(session.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(session.startedAt.formatted(.dateTime.weekday(.abbreviated).day().month().hour().minute()))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            Spacer(minLength: Theme.Spacing.xs)
            VStack(alignment: .trailing, spacing: Theme.Spacing.xxs) {
                Text("\(session.minutes) min")
                    .font(Theme.Typeface.callout.monospacedDigit())
                    .foregroundStyle(Theme.ink)
                Text(session.movesDone < session.movesTotal ? "\(session.movesDone) of \(session.movesTotal) moves" : "\(session.movesDone) moves")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
