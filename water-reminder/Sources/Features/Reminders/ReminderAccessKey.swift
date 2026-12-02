import SwiftUI

/// What makes a screen read notification permission again: the app coming back to the front, or
/// reminders being switched.
struct ReminderAccessKey: Hashable {
    let phase: ScenePhase
    let enabled: Bool
}
