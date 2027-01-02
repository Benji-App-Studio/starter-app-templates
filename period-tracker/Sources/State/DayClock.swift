import Foundation
import Observation
import UIKit

/// The one answer to "what day is it". Pages read it here, so an app left open over midnight, or carried into another time
/// zone, turns to the new day.
@Observable
final class DayClock {
    private(set) var today = Day(at: .now)
    /// From nine in the evening to six in the morning. Posy sleeps then.
    private(set) var isNight = DayClock.night(.now)

    func look() {
        let day = Day(at: .now), night = Self.night(.now)
        if day != today { today = day }
        if night != isNight { isNight = night }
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
                    try? await Task.sleep(for: .seconds(20))
                    await self.look()
                }
            }
        }
    }

    private static func night(_ date: Date) -> Bool {
        let hour = Calendar.current.component(.hour, from: date)
        return hour >= 21 || hour < 6
    }
}
