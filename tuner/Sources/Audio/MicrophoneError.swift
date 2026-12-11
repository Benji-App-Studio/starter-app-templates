import Foundation

/// Thrown when the device has no audio input to listen to.
enum MicrophoneError: Error {
    case noInput
}
