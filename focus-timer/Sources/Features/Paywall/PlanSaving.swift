import SwiftUI

/// What the yearly plan saves against the weekly one, in the break green.
struct PlanSaving: View {
    let percent: Int

    var body: some View {
        Text("Save \(percent)%")
            .font(Theme.Typeface.subheadline.weight(.semibold))
            .foregroundStyle(Theme.breakTone)
            .monospacedDigit()
    }
}
