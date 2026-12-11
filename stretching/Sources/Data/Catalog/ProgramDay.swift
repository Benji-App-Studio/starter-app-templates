import Foundation

/// One day of a program: the class to take that day.
struct ProgramDay: Hashable, Sendable {
    /// 1-based.
    let number: Int
    let classID: String

    var stretchClass: StretchClass? { Catalog.stretchClass(classID) }
}
