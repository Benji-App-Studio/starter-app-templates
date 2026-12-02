import Foundation

/// The sheets Settings opens: the two pickers and the two typed amounts.
enum SettingsSheet: String, Identifiable {
    case habit, currency, units, cost

    var id: String { rawValue }
}
