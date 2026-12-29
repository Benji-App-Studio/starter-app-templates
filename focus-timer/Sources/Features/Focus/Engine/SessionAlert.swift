import Foundation

/// The alerts a session or break can send.
enum SessionAlert {
    case nearlyDone, batchDone, breakOver

    var title: String {
        switch self {
        case .nearlyDone: "Nearly golden"
        case .batchDone: "Fresh out of the oven"
        case .breakOver: "Break's over"
        }
    }

    func body(name: String) -> String {
        switch self {
        case .nearlyDone: "\(Economy.headsUp) minutes to go. \(name) can smell the cookies already."
        case .batchDone: "\(name) finished the batch. Come and collect your cookies."
        case .breakOver: "\(name) is ready to bake again."
        }
    }
}
