import Foundation

/// Pages Home pushes: a day of the routine, and the notifications list.
enum HomeRoute: Hashable {
    case routine(Date)
    case inbox
}
