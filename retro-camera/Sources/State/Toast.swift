import Foundation

/// A short confirmation. Each has its own id, so the same words twice in a row show for their full time.
struct Toast: Equatable {
    let id = UUID()
    let text: String
}
