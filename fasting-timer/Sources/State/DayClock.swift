import Foundation
import Observation
import UIKit

/// The one answer to "what time is it" for words on a page. Pages read it here, so an app left open over midnight, or
/// carried into another time zone, turns to the new day.
@Observable
final class DayClock {
    /// `FastCalendar.dayNumber` of today.
    private(set) var today = FastCalendar.dayNumber(.now)
    /// Renewed every ten seconds while the app is open.
    private(set) var now = Date.now

    func look() {
        now = .now
        let day = FastCalendar.dayNumber(now)
        if day != today { today = day }
    }

    func run() async {
        await withTaskGroup(of: Void.self) { group in
            group.addTask {
                for await _ in NotificationCenter.default.notifications(named: UIApplication.significantTimeChangeNotification).map({ _ in () }) {
                    await self.look()
                }
            }
            group.addTask {
                while !Task.isCancelled {
                    try? await Task.sleep(for: .seconds(10))
                    await self.look()
                }
            }
        }
    }
}
