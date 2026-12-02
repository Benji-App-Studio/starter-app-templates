import Foundation

/// A day opened as a sheet from the Journal.
struct DayRoute: Identifiable, Hashable {
    let day: String
    var id: String { day }
}
