import SwiftUI

/// The pet in its look: kneading while it bakes, sleepy on a break or a pause, happy when done.
struct PetPicture: View {
    let state: FocusActivityAttributes.ContentState
    let isDone: Bool
    let size: CGFloat

    var body: some View {
        Image("live-\(state.look)-\(pose)")
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }

    private var pose: String {
        if state.isBreak || state.heldAt != nil { return "sleepy" }
        return isDone ? "happy" : "baking"
    }
}
