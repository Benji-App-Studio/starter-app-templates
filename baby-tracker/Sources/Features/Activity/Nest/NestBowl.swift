import SwiftUI

/// The inside of the nest. Night comes down over it like a blind when the baby falls asleep, and the one
/// who was awake sinks behind the rim while the sleeping one comes up. When the baby is born the egg
/// breaks open and the chick rises out of it.
struct NestBowl: View {
    /// The chick's height in widths of the bowl; the hatching one must be the same.
    static let chick = 0.7
    /// Nil while the nest is empty.
    let scene: NestStatus.Scene?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hatchings = 0
    @State private var isHatching = false

    var body: some View {
        GeometryReader { proxy in
            let side = proxy.size.width
            ZStack {
                Circle().fill(Theme.Nest.day)
                ZStack {
                    Rectangle().fill(Theme.Nest.night)
                    NestStars()
                }
                .offset(y: scene == .asleep || reduceMotion ? 0 : -side * 1.05)
                .opacity(scene == .asleep || !reduceMotion ? 1 : 0)
                sprite("art-chick", height: Self.chick, for: .awake, side: side)
                    .opacity(isHatching ? 0 : 1)
                if isHatching {
                    HatchingEgg(side: side)
                        .transition(.identity)
                }
                sprite("art-egg", height: 0.66, for: .egg, side: side)
                    .opacity(isHatching ? 0 : 1)
                sprite("art-chick-asleep", height: 0.56, for: .asleep, side: side)
                sprite("art-bird", height: 0.62, for: .parent, side: side)
            }
            .clipShape(.circle)
        }
        .aspectRatio(1, contentMode: .fit)
        .animation(Motion.reduced(Motion.dusk, reduceMotion: reduceMotion), value: scene)
        .task(id: hatchings) {
            guard hatchings > 0 else { return }
            try? await Task.sleep(for: Motion.hatchingTakes)
            isHatching = false
        }
        .onChange(of: scene) { old, new in
            guard old == .egg, new == .awake, !reduceMotion else { return }
            isHatching = true
            hatchings += 1
        }
        .sensoryFeedback(.success, trigger: hatchings)
        .accessibilityHidden(true)
    }

    private func sprite(_ art: String, height: CGFloat, for own: NestStatus.Scene, side: CGFloat) -> some View {
        let isIn = scene == own
        return Image(art)
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(height: side * height)
            .offset(y: isIn || reduceMotion ? side * 0.05 : side * 1.05)
            .opacity(isIn || !reduceMotion ? 1 : 0)
    }
}
