import SwiftUI

/// The app's drawn sky: air, sun, clouds, rain and hills. Every value can be animated, so a page turn
/// blows the clouds, a craving darkens the air and a smoke-free day clears it.
struct SkyScene: View, Animatable {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme

    /// 0 is a clear sky, 1 is closed with cloud.
    var haze = 0.3
    /// Where the sun stands along its arc: 0 rises on the left, 0.5 is noon, 1 sets on the right.
    var sun = 0.62
    /// 0 is no hills, 1 is hills over the lower part of the scene.
    var hills = 1.0
    /// How far the camera has walked, in pages. Near things move more than far ones. Reduce Motion stands still.
    var walk = 0.0
    /// 0 is dry and light, 1 is a dark sky with rain.
    var storm = 0.0
    /// Plain sky above the scene, for a page that can be pulled down.
    var headroom = 0.0
    /// 1 for skies that text stands on: quiet clouds without a line.
    var softness = 0.0
    /// Stops the slow drift, for scenes behind text and for scenes out of sight.
    var isStill = false

    var animatableData: AnimatablePair<AnimatablePair<Double, Double>, AnimatablePair<AnimatablePair<Double, Double>, AnimatablePair<Double, Double>>> {
        get { AnimatablePair(AnimatablePair(haze, sun), AnimatablePair(AnimatablePair(hills, walk), AnimatablePair(storm, softness))) }
        set {
            haze = newValue.first.first
            sun = newValue.first.second
            hills = newValue.second.first.first
            walk = newValue.second.first.second
            storm = newValue.second.second.first
            softness = newValue.second.second.second
        }
    }

    var body: some View {
        let painter = SkyPainter(haze: haze, sun: sun, hills: hills, walk: reduceMotion ? 0 : walk, storm: storm, isNight: colorScheme == .dark, softness: softness)
        TimelineView(.animation(minimumInterval: 1 / 30, paused: isStill || reduceMotion)) { timeline in
            // A short clock keeps the numbers small; the drift wraps, so its restart is never seen.
            let time = isStill || reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 86_400)
            Canvas { context, size in
                painter.paint(in: &context, size: size, headroom: headroom, time: time)
            }
        }
        .accessibilityHidden(true)
    }
}
