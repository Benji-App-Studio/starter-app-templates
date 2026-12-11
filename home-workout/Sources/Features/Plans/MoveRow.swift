import SwiftUI

/// A move in a list: the partner's pose, the name, the length, and a swap note when one applies.
struct MoveRow: View {
    let move: Move
    let partner: Partner
    let timing: WorkoutTiming

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            PartnerArt(partner: partner, pose: move.exercise.rawValue)
                .frame(width: 64, height: 64)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(move.exercise.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text("\(timing.work) seconds")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                if let reason = move.swapReason {
                    Label("Instead of \(move.original.title.lowercased()), for \(reason.reason)", systemImage: "arrow.triangle.swap")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.accent)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}
