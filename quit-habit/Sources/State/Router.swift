import Observation

/// Which full-screen page is up, and the pages under it. Every flow in the app goes through here: a
/// page opened from another one comes back to it, with everything the person had filled in.
@Observable
final class Router {
    private(set) var path: [MainSheet] = []
    private(set) var isForward = true
    /// The slip that just restarted the counter, kept for Undo for a few seconds.
    var pendingUndo: SlipUndo?

    var isOpen: Bool { !path.isEmpty }

    func open(_ sheet: MainSheet) {
        guard path.last != sheet else { return }
        isForward = true
        path.append(sheet)
    }

    /// Back to the page under this one, or to the tabs.
    func close() {
        guard !path.isEmpty else { return }
        isForward = false
        path.removeLast()
    }

    /// The person is done: back to the tabs, whatever was under this page.
    func finish() {
        path.removeAll()
    }

    /// Goes on to another flow instead of this one.
    func goOn(to sheet: MainSheet) {
        isForward = true
        path = [sheet]
    }
}
