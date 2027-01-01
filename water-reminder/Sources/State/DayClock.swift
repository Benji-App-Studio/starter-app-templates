import Foundation
import Observation
import UIKit

/// The one answer to "which day is it". Pages read it here, so an app left open over midnight, or carried into
/// another time zone, turns to the new day.
@Observable
final class DayClock {
    private(set) var today = DayKey.key()
    /// The time of the last look, for the pace mark. Renewed every few minutes while the app is open.
    private(set) var now = Date.now

    func look() {
        now = .now
        let key = DayKey.key(for: now)
        if key != today { today = key }
    }

    /// Looks again when the system says the day or the clock changed, and every two minutes.
    func run() async {
        await withTaskGroup(of: Void.self) { group in
            group.addTask {
                for await _ in NotificationCenter.default.notifications(named: UIApplication.significantTimeChangeNotification).map({ _ in () }) {
                    await self.look()
                }
            }
            group.addTask {
                while !Task.isCancelled {
                    try? await Task.sleep(for: .seconds(120))
                    await self.look()
                }
            }
        }
    }
}
