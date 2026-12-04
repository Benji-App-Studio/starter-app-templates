import Observation

/// Which full-screen flow is up. Every modal in the app goes through here so the celebration
/// queue knows when the screen is free.
@Observable
final class Router {
    var sheet: MainSheet?
    /// The slip that just restarted the counter, kept for Undo for a few seconds.
    var pendingUndo: SlipUndo?

    func open(_ sheet: MainSheet) {
        self.sheet = sheet
    }

    func close() {
        sheet = nil
    }
}
