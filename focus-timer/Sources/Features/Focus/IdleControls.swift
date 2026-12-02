import SwiftUI

/// Before a session: what you are working on, a few suggestions, and Start.
struct IdleControls: View {
    let minutes: Int
    @Binding var label: String
    let suggestions: [String]
    let onStart: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            LabelField(label: $label)
            LabelChips(suggestions: suggestions, label: $label)
            PrimaryButton(title: "Start \(minutes) min", systemImage: "play.fill", action: onStart)
        }
    }
}
