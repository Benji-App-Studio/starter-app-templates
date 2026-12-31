import Foundation

/// Where the day stands against the nap plan the parent set.
enum NapStatus: Equatable {
    case sleeping
    case next(Date)
    case overdue(Date)
    case done

    func text(now: Date) -> String {
        switch self {
        case .sleeping: "Sleeping now"
        case .next(let date): "Next nap at \(Format.time(date))"
        case .overdue(let date): "Past naptime by \(Format.duration(now.timeIntervalSince(date), showSeconds: false))"
        case .done: "Naps done for today"
        }
    }
}
