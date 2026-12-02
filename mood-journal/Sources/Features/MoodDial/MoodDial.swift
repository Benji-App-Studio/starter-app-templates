import SwiftUI

/// The signature interaction: drag the face along a curved colour field, or tap anywhere on the
/// arc to send the face to that mood. While dragging, the face's mouth and eyes follow the finger
/// continuously and crossing into a new mood ticks a haptic; on release (or a tap) the face settles
/// onto the nearest mood (smooth, no overshoot) and `onCommit` fires. The parent keys its screen wash
/// to `Mood(progress:)`, so the whole page crossfades to the mood as the face moves.
///
/// Only the face picks up a drag; the rest of the dial answers taps. A vertical swipe that starts on
/// the arc therefore still scrolls the page. VoiceOver reads one adjustable "Mood" control with the
/// five moods as its values, plus one action per mood.
struct MoodDial: View {
    @Binding var progress: Double
    var isEnabled = true
    /// What VoiceOver reads as the value, when the face position alone would mislead (a mood not
    /// chosen yet sits at okay).
    var valueLabel: String?
    var onCommit: (Mood) -> Void = { _ in }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var width = DialMetrics.defaultWidth
    @State private var isDragging = false
    @State private var commits = 0

    private var geometry: DialGeometry { DialGeometry(width: width) }
    private var band: Mood { Mood(progress: progress) }

    var body: some View {
        ZStack(alignment: .topLeading) {
            DialTrack(geometry: geometry)
            DialFaceToken(progress: progress)
                .animation(Motion.quick) { $0.scaleEffect(faceScale) }
                .contentShape(.circle)
                .gesture(drag, isEnabled: isEnabled)
                .position(geometry.point(at: progress))
        }
        .frame(maxWidth: .infinity)
        .frame(height: geometry.height)
        .coordinateSpace(.named(Self.space))
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .contentShape(.rect)
        .gesture(tap, isEnabled: isEnabled)
        .sensoryFeedback(.selection, trigger: band) { _, _ in isEnabled }
        .sensoryFeedback(.success, trigger: commits)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Mood")
        .accessibilityValue(valueLabel ?? band.label)
        .accessibilityHint(isEnabled ? "Swipe up or down to pick a mood, or double-tap to keep \(band.label.lowercased())" : "")
        .accessibilityAdjustableAction { direction in
            guard isEnabled else { return }
            let step = direction == .increment ? 1 : -1
            choose(Mood(score: band.rawValue + step))
        }
        .accessibilityAction {
            if isEnabled { choose(band) }
        }
        .accessibilityActions {
            if isEnabled {
                ForEach(Mood.allCases) { mood in
                    Button(mood.label) { choose(mood) }
                }
            }
        }
    }

    private static let space = "mood-dial"

    private var faceScale: CGFloat {
        if !isEnabled { return DialMetrics.restingScale }
        return isDragging && !reduceMotion ? Motion.lift : 1
    }

    /// Picked up by the face only; positions are read in the whole dial's space.
    private var drag: some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .named(Self.space))
            .onChanged { value in
                isDragging = true
                progress = geometry.progress(forX: value.location.x)
            }
            .onEnded { _ in
                isDragging = false
                choose(band)
            }
    }

    /// A tap on the arc sends the face to the nearest mood, so the dial works without dragging.
    private var tap: some Gesture {
        SpatialTapGesture()
            .onEnded { value in
                choose(Mood(progress: geometry.progress(forX: value.location.x)))
            }
    }

    /// Settles the face onto a mood and commits it.
    private func choose(_ mood: Mood) {
        if reduceMotion {
            progress = mood.progress
        } else {
            withAnimation(Motion.settle) { progress = mood.progress }
        }
        commits += 1
        onCommit(mood)
    }
}
