import SwiftUI

/// The check-in time at the top of Settings: a heading, what it sets, and four keys.
struct CheckinSection: View {
    @Binding var selection: String
    /// The chosen time, "6:30 PM".
    let time: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                SettingsHeading(title: "Check-in time")
                Text("New habits remind you at \(time)")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .monospacedDigit()
                    .contentTransition(.opacity)
            }
            CheckinKeys(selection: $selection)
        }
    }
}
