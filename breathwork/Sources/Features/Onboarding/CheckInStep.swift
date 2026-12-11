import SwiftUI

/// Step 6: a local check-in (in place of the reference's tracking prompt).
struct CheckInStep: View {
    @Binding var feeling: Feeling?

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            StepText(emphasis: "How do you feel right now?",
                     detail: "Just for you. It stays on this phone and shows in Progress.")
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(Feeling.allCases) { option in
                    DuskOptionRow(title: option.title, symbol: option.symbol, isSelected: feeling == option) {
                        feeling = option
                    }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: feeling)
    }
}
