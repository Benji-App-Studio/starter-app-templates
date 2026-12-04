import Foundation

extension String {
    /// nil for an empty string, so optional detail lines disappear.
    nonisolated var nilIfEmpty: String? { isEmpty ? nil : self }
}
