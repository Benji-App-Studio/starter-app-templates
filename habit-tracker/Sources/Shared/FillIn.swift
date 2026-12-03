import SwiftUI

/// The screens whose chart, bars or meter fill in the first time they appear in a launch.
enum FillInScreen: Hashable {
    case stats, moods, me, group
}

extension View {
    /// Drives `progress` from 0 to 1 the first time this screen appears in a launch, so its chart or
    /// bars grow in once. Later visits, switching tabs back, and Reduce Motion start full.
    func fillIn(_ screen: FillInScreen, progress: Binding<Double>) -> some View {
        modifier(FillIn(screen: screen, progress: progress))
    }
}

private struct FillIn: ViewModifier {
    let screen: FillInScreen
    @Binding var progress: Double

    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content.onAppear {
            guard !reduceMotion, !model.filledIn.contains(screen) else {
                progress = 1
                return
            }
            model.filledIn.insert(screen)
            progress = 0
            withAnimation(Motion.fill) { progress = 1 }
        }
    }
}
