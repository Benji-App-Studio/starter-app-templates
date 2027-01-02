import Foundation

/// What is printed on the ticket of a finished session.
struct Ticket: Hashable {
    let title: String
    let date: Date
    let breaths: Int
    let seconds: Int
    let streak: Int

    var length: String { seconds < 60 ? "\(seconds) s" : Formats.minutes((seconds + 30) / 60) }
}
