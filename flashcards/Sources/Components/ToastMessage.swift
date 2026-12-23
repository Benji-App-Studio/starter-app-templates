import Foundation

/// A short message that floats above the content and goes away on its own.
struct ToastMessage: Equatable, Identifiable {
    let id = UUID()
    let text: String
    var symbol: String = "checkmark.circle.fill"
    var actionTitle: String?
}
