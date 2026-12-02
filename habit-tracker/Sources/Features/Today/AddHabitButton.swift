import SwiftUI

/// The round accent key in the Today header that opens the editor.
struct AddHabitButton: View {
    let action: () -> Void

    var body: some View {
        Button("Add a habit", systemImage: "plus", action: action)
            .labelStyle(.iconOnly)
            .font(.title3.weight(.semibold))
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .foregroundStyle(Theme.onAccent)
            .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
            .background(Theme.accent, in: .circle)
            .buttonStyle(PressStyle())
    }
}
