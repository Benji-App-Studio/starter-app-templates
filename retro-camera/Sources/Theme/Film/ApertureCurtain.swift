import Observation
import SwiftUI

/// Closes the blades over the whole app, makes a change behind them and opens them again.
@Observable
final class ApertureCurtain {
    private(set) var openness = 1.0
    private(set) var isMoving = false

    /// A second change waits until the first movement is over.
    func cover(change: () -> Void) async {
        while isMoving { try? await Task.sleep(for: Motion.bladesHold) }
        isMoving = true
        // The blades are drawn once while open, so closing starts from there.
        try? await Task.sleep(for: .milliseconds(20))
        await Motion.play(Motion.bladesClose) { openness = 0 }
        change()
        await untilQuiet()
        await Motion.play(Motion.bladesOpen) { openness = 1 }
        isMoving = false
    }

    /// Building a new screen holds up the main thread, and blades that open meanwhile would only be seen
    /// open. So they stay closed until a few short sleeps in a row end on time.
    private func untilQuiet() async {
        let clock = ContinuousClock()
        let limit = clock.now + Motion.bladesLongestHold
        try? await Task.sleep(for: Motion.bladesHold)
        var onTime = 0
        while onTime < 4, clock.now < limit {
            let start = clock.now
            try? await Task.sleep(for: .milliseconds(16))
            onTime = clock.now - start < .milliseconds(34) ? onTime + 1 : 0
        }
    }
}
