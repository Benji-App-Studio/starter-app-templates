import SwiftUI

/// Today once it is written: the dial resting at the day's mood, the page, the streak plant,
/// and two quiet ways on. The two buttons stack at accessibility text sizes.
struct SavedDayView: View {
    let checkIn: CheckIn
    let streak: Int
    /// True when unsaved edits to today are waiting, so Edit picks them up.
    var hasDraft = false
    let onEdit: () -> Void
    let onSeeYear: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.section) {
            VStack(spacing: Theme.Spacing.xs) {
                MoodDial(progress: .constant(checkIn.mood.progress), isEnabled: false)
                MoodReadout(mood: checkIn.mood)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Mood, \(checkIn.mood.label)")
            CheckInSummary(checkIn: checkIn)
            StreakPanel(streak: streak)
            AdaptiveStack(spacing: Theme.Spacing.sm) {
                SecondaryButton(title: hasDraft ? "Continue editing" : "Edit today", action: onEdit)
                SecondaryButton(title: "See the year", action: onSeeYear)
            }
        }
    }
}
