import SwiftUI

/// The story's first batch: hold the button and it bakes. Letting go once empties the bar and the
/// pet asks for one more try; after that the pet finishes by itself, so nobody gets stuck here.
@Observable
final class FirstBake {
    private(set) var isOn = false
    /// How much of the batch is baked, from 0 to 1.
    private(set) var share = 0.0
    private(set) var hasLetGo = false
    private var oven: Task<Void, Never>?

    func start(then finish: @escaping () -> Void) {
        guard !isOn else { return }
        isOn = true
        withAnimation(Motion.firstBake) { share = 1 }
        oven = Task {
            try? await Task.sleep(for: Motion.firstBakeStay)
            if Task.isCancelled { return }
            finish()
        }
    }

    func letGo() {
        guard isOn, !hasLetGo else { return }
        stop()
        hasLetGo = true
    }

    /// Back to a cold oven, for leaving the step in either direction.
    func reset() {
        stop()
        hasLetGo = false
    }

    private func stop() {
        oven?.cancel()
        oven = nil
        isOn = false
        withAnimation(Motion.step) { share = 0 }
    }
}
