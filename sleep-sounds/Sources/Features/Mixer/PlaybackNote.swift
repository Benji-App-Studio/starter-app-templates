import Foundation

/// Why the mix is not playing when the person did not stop it, said under the play button.
enum PlaybackNote: Equatable {
    /// A call, an alarm or another app took the sound. The mix carries on when it ends.
    case interrupted
    /// The interruption ended but iOS asked apps not to resume on their own.
    case tookOver
    /// Headphones or a speaker went away mid-mix, so it paused instead of playing out loud.
    case outputRemoved
    /// The audio session or the loops could not start.
    case couldNotStart

    var symbol: String {
        switch self {
        case .interrupted, .tookOver: "phone.connection"
        case .outputRemoved: "headphones"
        case .couldNotStart: "speaker.slash"
        }
    }

    var message: String {
        switch self {
        case .interrupted: "Paused for a call or another app. The mix carries on when it ends."
        case .tookOver: "Another app is using the sound. Press play to carry on."
        case .outputRemoved: "Paused when the headphones disconnected. Press play to carry on."
        case .couldNotStart: "The mix could not start. If a call or another app is playing, end it and press play again."
        }
    }
}
