import Foundation

/// A photo chosen for a new moment, waiting for its caption.
struct PickedPhoto: Identifiable {
    let id = UUID()
    let data: Data
}
