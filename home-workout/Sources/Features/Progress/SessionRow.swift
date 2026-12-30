import SwiftUI

struct SessionRow: View {
    let session: WorkoutSession
    @Environment(\.dynamicTypeSize) private var typeSize

    private var date: String {
        session.startedAt.formatted(.dateTime.weekday(.abbreviated).day().month().hour().minute())
    }

    private var moves: String {
        session.movesDone < session.movesTotal ? "\(session.movesDone) of \(session.movesTotal) moves" : session.movesDone.counted("move")
    }

    var body: some View {
        if typeSize.isAccessibilitySize {
            // At the largest sizes the side-by-side row breaks words; stack it instead.
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(session.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(date)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                Text("\(session.minutes) min, \(moves)")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            .padding(.vertical, Theme.Spacing.xxs)
            .accessibilityElement(children: .combine)
        } else {
            row
        }
    }

    private var row: some View {
        HStack(spacing: Theme.Spacing.md) {
            PartnerArt(partner: Partner(rawValue: session.partner) ?? .juno, pose: "cheer")
                .frame(width: 48, height: 48)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(session.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(date)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            Spacer(minLength: Theme.Spacing.xs)
            VStack(alignment: .trailing, spacing: Theme.Spacing.xxs) {
                Text("\(session.minutes) min")
                    .font(Theme.Typeface.callout.monospacedDigit())
                    .foregroundStyle(Theme.ink)
                Text(moves)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
