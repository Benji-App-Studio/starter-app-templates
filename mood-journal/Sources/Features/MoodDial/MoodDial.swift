import SwiftUI

/// The signature interaction: drag the face along a curved colour field. The face's mouth and eyes
/// follow the finger continuously; crossing into a new mood ticks a haptic; on release the face
/// settles onto the nearest mood (smooth, no overshoot) and `onCommit` fires. The parent keys its
/// screen wash to `Mood(progress:)`, so the whole page crossfades to the mood as the face moves.
struct MoodDial: View {
    @Binding var progress: Double
    var isEnabled = true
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
                .position(geometry.point(at: progress))
        }
        .frame(maxWidth: .infinity)
        .frame(height: geometry.height)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .contentShape(.rect)
        .gesture(drag, isEnabled: isEnabled)
        .sensoryFeedback(.selection, trigger: band) { _, _ in isEnabled }
        .sensoryFeedback(.success, trigger: commits)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Mood")
        .accessibilityValue(band.label)
        .accessibilityAdjustableAction { direction in
            guard isEnabled else { return }
            let step = direction == .increment ? 1 : -1
            let next = Mood(score: band.rawValue + step)
            progress = next.progress
            onCommit(next)
        }
    }

    private var faceScale: CGFloat {
        if !isEnabled { return DialMetrics.restingScale }
        return isDragging && !reduceMotion ? Motion.lift : 1
    }

    private var drag: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                isDragging = true
                progress = geometry.progress(forX: value.location.x)
            }
            .onEnded { _ in
                isDragging = false
                settle()
            }
    }

    /// Snaps to the nearest mood and commits it.
    private func settle() {
        let mood = band
        if reduceMotion {
            progress = mood.progress
        } else {
            withAnimation(Motion.settle) { progress = mood.progress }
        }
        commits += 1
        onCommit(mood)
    }
}
