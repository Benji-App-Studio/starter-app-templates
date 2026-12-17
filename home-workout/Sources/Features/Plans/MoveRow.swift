import SwiftUI

/// A move in a list: the partner's pose, the name, the length, and a swap note when one applies.
struct MoveRow: View {
    let move: Move
    let partner: Partner
    let timing: WorkoutTiming
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            // At the largest sizes the name needs the whole width; the pose stays in the info sheet.
            if !typeSize.isAccessibilitySize {
                PartnerArt(partner: partner, pose: move.exercise.rawValue, stage: false)
                    .frame(width: 56, height: 56)
                    .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.control))
            }
            VStack(alignment: .leading, spacing: 2) {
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
            .multilineTextAlignment(.leading)
            Spacer(minLength: Theme.Spacing.xs)
            Image(systemName: "info.circle")
                .font(.title3)
                .foregroundStyle(Theme.muted)
                .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }
}
