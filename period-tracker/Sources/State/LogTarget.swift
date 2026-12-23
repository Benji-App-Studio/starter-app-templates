import Foundation

/// The day the day editor is open on.
struct LogTarget: Identifiable, Hashable {
    let day: Date
    var id: Date { day }
}
