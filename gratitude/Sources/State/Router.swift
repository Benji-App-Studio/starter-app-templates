import Observation
import SwiftUI

/// What the signed-in app is showing: the tab, and the sheets any screen can open
/// (Profile & Settings, the paywall, a new journal entry).
@Observable
final class Router {
    var tab: AppTab = .journal
    var showsProfile = false
    var showsPaywall = false
    /// A new entry to write, opened from anywhere (the session nudge, a challenge day).
    var draft: EntryDraft?

    /// Opens the paywall sheet, closing Profile first when it is up (one sheet at a time).
    func openPaywall() {
        guard showsProfile else {
            showsPaywall = true
            return
        }
        showsProfile = false
        Task {
            try? await Task.sleep(for: .milliseconds(450))
            showsPaywall = true
        }
    }

    func writeEntry(_ draft: EntryDraft = EntryDraft()) {
        tab = .journal
        self.draft = draft
    }
}
