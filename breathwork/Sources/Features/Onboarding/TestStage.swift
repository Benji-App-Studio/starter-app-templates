/// Where the breath test is.
enum TestStage: Equatable {
    /// Explains the test; the main button starts it.
    case intro
    /// Three seconds to fill up.
    case inhale
    /// Waiting for a press on the hold button.
    case ready
    /// Timing the out-breath while the button is held.
    case timing
}
