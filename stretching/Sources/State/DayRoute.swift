import Foundation

/// Opens a class as a given day of a program, so finishing it marks that day done.
struct DayRoute: Hashable {
    let programID: String
    let day: Int
}
