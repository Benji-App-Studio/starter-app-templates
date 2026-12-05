import Foundation
import SwiftData

/// Pushed screens inside a tab's navigation stack. Every tab resolves them with `appDestinations()`.
enum Route: Hashable {
    case course(String)
    case command(String)
    case catalog(CourseKind)
    case commands
    case article(String)
    case walk(PersistentIdentifier)
}
