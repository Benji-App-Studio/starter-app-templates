import SwiftUI

/// Biscuit, the app's puppy, in one of its poses. Art made for this template.
///
/// Small pictures in lists stay still. Where Biscuit is the subject (`moves: true`) the pose is a clip
/// in which he really does it: he sits down, rolls over, drops the ball. Each clip starts and ends on
/// the still, so the still can stand in until the first frame is up, and always under Reduce Motion.
struct Mascot: View {
    let pose: MascotPose
    var size: CGFloat = Theme.Size.stepArt
    var moves = false
    /// False holds the clip on its frame, for a stage that is covered.
    var isPlaying = true

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.pageIsOpen) private var pageIsOpen
    @State private var clipIsReady = false

    var body: some View {
        let clip = moves && !reduceMotion ? pose.clip : nil
        Image(pose.assetName)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .opacity(clip != nil && clipIsReady ? 0 : 1)
            .overlay {
                if let clip {
                    // The clip has room round the still for a jump or a stretched paw.
                    LoopView(url: clip, isPlaying: isPlaying && pageIsOpen, isReady: $clipIsReady)
                        .frame(width: size / MascotPose.partOfClip, height: size / MascotPose.partOfClip)
                        .id(clip)
                }
            }
            .onChange(of: pose) { clipIsReady = false }
            .accessibilityHidden(true)
    }
}

extension EnvironmentValues {
    /// False on a tab that is not on screen. The tabs keep their pages, but Biscuit rests there.
    @Entry var pageIsOpen = true
}
