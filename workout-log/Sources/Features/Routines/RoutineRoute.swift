import Foundation

/// Pushes the routine editor, for a new routine or an existing one.
enum RoutineRoute: Hashable {
    case new
    case edit(Routine)
}
