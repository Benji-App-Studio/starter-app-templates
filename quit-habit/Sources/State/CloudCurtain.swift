import SwiftUI

/// Changes the whole app behind cloud: the banks close over the screen, the change is made while
/// nothing can be seen, and they part again. `RootView` draws it.
@Observable
final class CloudCurtain {
    /// 0 is open, 1 is covered, 2 is open again.
    private(set) var progress = 0.0
    private(set) var isMoving = false

    func change(_ work: @escaping () -> Void) {
        guard !isMoving else { return }
        progress = 0
        isMoving = true
        Task {
            // The banks stand outside the screen for one moment, so they come in instead of fading in.
            try? await Task.sleep(for: .milliseconds(30))
            withAnimation(Motion.bankClose) { progress = 1 }
            try? await Task.sleep(for: Motion.bankCloses)
            work()
            // The new screen builds and settles while it is covered.
            try? await Task.sleep(for: Motion.bankHolds)
            withAnimation(Motion.bankPart) { progress = 2 }
            try? await Task.sleep(for: Motion.bankParts)
            isMoving = false
        }
    }
}
