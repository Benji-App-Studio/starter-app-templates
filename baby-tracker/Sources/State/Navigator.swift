import Observation
import SwiftUI

/// Where the person is in the app: the open tab, the pages pushed over it, the one sheet on screen, and
/// what the header's buttons set for History and Trends. Lives as long as the main screen.
@Observable
final class Navigator {
    var tab = AppTab.activity
    var path: [Page] = []
    var sheet: AppSheet?

    /// Set by the arrival sheet, carried out once it has gone.
    var birth: Birth?
    /// Goes up after a save without a sheet, like a sleep started with one tap.
    var quickSaves = 0
    /// Goes up each time a new entry may fly into the nest.
    var landings = 0

    // MARK: History

    var day = Calendar.current.startOfDay(for: .now)
    var showsWeekGrid = false
    var hiddenCards: Set<CardKind> = []

    // MARK: Trends

    var range = TrendRange.week

    /// Opens a new entry, or the plans once the trial is over.
    func log(_ kind: LogKind, for profile: UUID, model: AppModel) {
        sheet = model.canLog ? .log(.new(kind, profile)) : .plans
    }

    func edit(_ entry: LogEntry) { sheet = .log(.edit(entry)) }
}
