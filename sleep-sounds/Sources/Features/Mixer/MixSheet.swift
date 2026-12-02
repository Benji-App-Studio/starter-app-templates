import Foundation

/// The two sheets the mixer opens.
enum MixSheet: String, Identifiable {
    case timer, save

    var id: String { rawValue }
}
