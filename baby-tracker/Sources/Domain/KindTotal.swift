import Foundation

/// How often one kind was logged in a day, and its totals, one per line.
struct KindTotal: Identifiable {
    let kind: LogKind
    let count: Int
    let lines: [String]

    var id: LogKind { kind }
}
