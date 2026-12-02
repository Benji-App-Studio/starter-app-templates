import SwiftUI

/// A ruled line that fills from the left with how much of a limit is used. `mark`, when given, is
/// a short ink tick at that share: where the fill should be by today.
struct RuleMeter: View {
    let progress: Double
    let color: Color
    var mark: Double?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Capsule()
            .fill(Theme.track)
            .overlay(alignment: .leading) {
                Capsule()
                    .fill(color)
                    .scaleEffect(x: min(1, max(0, progress)), y: 1, anchor: .leading)
            }
            .frame(height: Theme.Stroke.meter)
            .overlay {
                if let mark {
                    PaceTick(share: mark)
                        .stroke(Theme.ink, lineWidth: Theme.Stroke.paceMark)
                        .frame(height: Theme.Size.paceMark)
                }
            }
            .animation(reduceMotion ? nil : Motion.count, value: progress)
            .accessibilityHidden(true)
    }
}
