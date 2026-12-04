import SwiftUI

/// Under an exercise's sets: a raised bar that adds one more set.
struct AddSetRow: View {
    let exerciseName: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label("Add set", systemImage: "plus")
                .textCase(.uppercase)
                .font(Theme.Typeface.button)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity)
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(RaisedButtonStyle(face: Theme.surface, lip: Theme.hairline))
        .accessibilityLabel("Add a set to \(exerciseName)")
    }
}
