import Foundation

enum CaptureError: LocalizedError {
    case noCamera, notRunning, noImage

    var errorDescription: String? {
        switch self {
        case .noCamera: "This device has no front camera."
        case .notRunning: "The camera is not ready yet. Try again in a moment."
        case .noImage: "The photo could not be saved. Try again."
        }
    }
}
