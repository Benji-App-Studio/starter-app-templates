import SwiftUI

/// The hero of every screen: a mesh of the mixed sounds' hues, its points drifting very slowly.
/// This is the app's one ambient loop. Under Reduce Motion the points stand still and a change
/// of hues is a plain crossfade.
struct NightMesh: View {
    /// Sound hues, first three used. Empty rests on the deep violet.
    let hues: [UInt32]

    @Environment(\.self) private var environment
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var from: [Color.Resolved] = []
    @State private var to: [Color.Resolved] = []
    @State private var changedAt = Date.distantPast

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 24, paused: reduceMotion)) { context in
            MeshGradient(
                width: 3,
                height: 3,
                points: MeshDrift.points(time: reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate),
                colors: colors(at: context.date).map { Color($0) }
            )
            .animation(reduceMotion ? Motion.color : nil, value: to)
        }
        .accessibilityHidden(true)
        .onAppear(perform: reset)
        .onChange(of: hues) { retarget() }
        .onChange(of: colorScheme) { reset() }
    }

    /// While a change is in flight the colors blend on the drift's own clock; at rest they are `to`.
    private func colors(at date: Date) -> [Color.Resolved] {
        guard to.count == MeshPalette.count else {
            return MeshPalette.colors(for: hues, in: environment)
        }
        guard !reduceMotion, from.count == MeshPalette.count else { return to }
        let progress = date.timeIntervalSince(changedAt) / Motion.colorDuration
        guard progress < 1 else { return to }
        // Ease in and out, like the rest of the app's motion.
        let eased = progress * progress * (3 - 2 * progress)
        return zip(from, to).map { MeshPalette.blend($0, $1, by: eased) }
    }

    private func reset() {
        to = MeshPalette.colors(for: hues, in: environment)
        from = to
    }

    private func retarget() {
        let now = Date.now
        from = colors(at: now)
        to = MeshPalette.colors(for: hues, in: environment)
        changedAt = now
    }
}
