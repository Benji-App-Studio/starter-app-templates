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

    func writeEntry(_ draft: EntryDraft = EntryDraft()) {
        tab = .journal
        self.draft = draft
    }
}
