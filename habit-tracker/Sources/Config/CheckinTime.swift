import Foundation

/// One answer to "When will you check in?": the default reminder time for new habits.
struct CheckinTime: Identifiable, Hashable {
    let id: String
    let label: String
    let symbol: String
    let time: ClockTime

    /// "6:30 PM" in the device's clock format.
    var formatted: String { time.formatted }
}
