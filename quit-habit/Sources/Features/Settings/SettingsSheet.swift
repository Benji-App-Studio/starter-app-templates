import Foundation

/// The pickers Settings opens as sheets.
enum SettingsSheet: String, Identifiable {
    case habit, currency

    var id: String { rawValue }
}
