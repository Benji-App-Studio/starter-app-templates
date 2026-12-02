import SwiftUI

/// The last row of an exercise's table: adds one more set.
struct AddSetRow: View {
    let exerciseName: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label("Add set", systemImage: "plus")
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.muted)
                .frame(maxWidth: .infinity)
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Add a set to \(exerciseName)")
    }
}
