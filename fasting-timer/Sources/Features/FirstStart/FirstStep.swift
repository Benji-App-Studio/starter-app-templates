import Foundation

/// The pages of the first start, in order. Each answer changes the candle, the times, the pages of the app or a limit.
/// To leave a page out, take its line away here and in `OnboardingView.question`.
enum FirstStep: Int, CaseIterable {
    case welcome, lastBite, firstBite, experience, care, keeps, body, name, candle, reminders

    /// The body is asked only when someone wants to write down meals or weight.
    static func steps(asksBody: Bool) -> [FirstStep] { allCases.filter { $0 != .body || asksBody } }

    /// These pages show the whole table.
    var showsTable: Bool { self == .welcome || self == .candle }

    /// How thick the candle is when this page is open.
    var depth: Double {
        let first = FirstStep.lastBite.rawValue, last = FirstStep.name.rawValue
        return min(1, max(0, Double(rawValue - first) / Double(last - first) * 0.9))
    }
}
